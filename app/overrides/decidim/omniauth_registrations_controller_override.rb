if defined?(Decidim::Federa::OmniauthCallbacksController)

  module Decidim
    module Federa
      class OmniauthCallbacksController

        def create
          form_params = user_params_from_oauth_hash || params.require(:user).permit!
          form_params.merge!(params.require(:user).permit!) if params.dig(:user).present?
          origin = Base64.strict_decode64(params['RelayState']) rescue ''

          invitation_token = invitation_token(origin) || params.dig(:user, :invitation_token)
          verified_e = verified_email

          # nel caso la form di integrazione dati viene presentata
          invited_user = nil
          if invitation_token.present?
            invited_user = resource_class.find_by_invitation_token(invitation_token, true)
            invited_user.nickname = nil # Forzo nickname a nil per invalidare il valore normalizzato di Decidim di default
            form_params[:name] = params.dig(:user, :name).present? ? params.dig(:user, :name) : invited_user.name
            @form = form(OmniauthFederaRegistrationForm).from_params(invited_user.attributes.merge(form_params))
            @form.invitation_token = invitation_token
            @form.email ||= invited_user.email
            verified_e = invited_user.email
          else
            if oauth_data[:uid].present? && (u = current_organization.users.find_by(fiscal_code: oauth_data[:uid]))
              form_params[:name] = u.name
              form_params[:nickname] = u.nickname
            else
              form_params[:name] = params.dig(:user, :name) if params.dig(:user, :name).present? && isnt_cie_or_cns?
              form_params[:nickname] = params.dig(:user, :nickname) if params.dig(:user, :nickname).present? && isnt_cie_or_cns?
            end
            @form = form(OmniauthFederaRegistrationForm).from_params(form_params)
            @form.email ||= verified_e
            verified_e ||= form_params.dig(:email)
          end

          # Controllo che non esisti un'altro account con la stessa email utilizzata con FEDERA
          # in quanto a fine processo all'utente viene aggiornata l'email e il tutto protrebbe essere invalido
          if invited_user.present? && form_params.dig(:raw_data, :info, :email).present? && invited_user.email != form_params.dig(:raw_data, :info, :email) &&
            current_organization.users.where(email: form_params.dig(:raw_data, :info, :email)).where.not(id: invited_user.id).present?
            set_flash_message :alert, :failure, kind: "FedERa", reason: t("decidim.devise.omniauth_registrations.create.email_already_exists")
            return redirect_to after_omniauth_failure_path_for(resource_name)
          end

          existing_identity = Identity.find_by(
            user: current_organization.users,
            provider: @form.provider,
            uid: @form.uid
          )

          CreateOmniauthFederaRegistration.call(@form, verified_e) do
            on(:ok) do |user|
              # Se l'identità FEDERA è già utilizzata da un altro account
              if invited_user.present? && invited_user.email != user.email
                set_flash_message :alert, :failure, kind: "FedERa", reason: t("decidim.devise.omniauth_registrations.create.email_already_exists")
                return redirect_to after_omniauth_failure_path_for(resource_name)
              end

              # match l'utente dell'invitation token passato come relay_state in FEDERA Strategy,
              # associo l'identity FEDERA all'utente creato nell'invitation e aggiorno l'email dell'utente con quella dello FEDERA.
              if invitation_token.present? && invited_user.present? && invited_user.email == user.email
                # per accettare resource_class.accept_invitation!(devise_parameter_sanitizer.sanitize(:accept_invitation).merge(invitation_token: invitation_token))
                user = resource_class.find_by_invitation_token(invitation_token, true)
                # nuovo utente senza password, fallirebbero le validazioni
                token = ::Devise.friendly_token
                user.password = token
                user.password_confirmation = token
                user.save(validate: false)
                user.accept_invitation!
              end

              if user.active_for_authentication?
                if existing_identity
                  Decidim::ActionLogger.log(:login, user, existing_identity, {})
                else
                  i = user.identities.find_by(uid: @form.uid) rescue nil
                  Decidim::ActionLogger.log(:registration, user, i, {})
                end
                sign_in_and_redirect user, verified_email: verified_e, event: :authentication
                set_flash_message :notice, :success, kind: "FedERa"
              else
                expire_data_after_sign_in!
                user.resend_confirmation_instructions unless user.confirmed?
                redirect_to decidim.root_path
                flash[:notice] = t("devise.registrations.signed_up_but_unconfirmed")
              end
            end

            on(:invalid) do
              set_flash_message :notice, :success, kind: "FedERa"
              render :new
            end

            on(:error) do |user|
              set_flash_message :alert, :failure, kind: "FedERa", reason: user.errors.full_messages.try(:first)

              render :new
            end
          end
        end

      end
    end
  end

end

