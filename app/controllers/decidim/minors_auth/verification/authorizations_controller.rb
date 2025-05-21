require 'decidim/minors_auth/utils'

module Decidim
  module MinorsAuth
    module Verification
      class AuthorizationsController < ::Decidim::Verifications::ApplicationController

        before_action :check_authorization, only: [:new, :edit]

        def new
        end

        def edit
        end

        def check_authorization
          redirect_to(decidim.account_path, flash: { error: I18n.t('.new.missing', scope: 'decidim.authorizations') }) && return unless current_user.fiscal_code

          handler = Decidim::MinorsAuth::Utils.run_cf_authorization(current_user, current_user.fiscal_code)
          if handler && handler.valid? && Decidim::Authorization.find_by(user: handler.user, name: handler.handler_name).try(:granted?)
            redirect_to(stored_location_for(current_user || :user) || decidim.root_path, flash: { notice: I18n.t('.new.granted', scope: 'decidim.authorizations') }) && return
            # redirect_to(decidim_verifications.authorizations_path, flash: { notice: I18n.t('.new.granted', scope: 'decidim.authorizations') }) && return
          end

          message = handler.errors.messages.dig(:document_number).last || I18n.t('.new.ungranted', scope: 'decidim.authorizations') rescue I18n.t('.new.ungranted', scope: 'decidim.authorizations')
          redirect_to(decidim_verifications.authorizations_path, flash: { error: message })
        end

        def skip_store_location?
          return true
        end
      end
    end
  end
end