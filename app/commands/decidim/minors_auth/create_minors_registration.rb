require 'decidim/minors_auth/utils'

module Decidim
  module MinorsAuth
    class CreateMinorsRegistration < ::Decidim::CreateRegistration

      private

      def create_user
        @user = User.create!(
          email: form.email,
          name: form.name,
          nickname: form.nickname,
          password: form.password,
          password_confirmation: form.password_confirmation,
          organization: form.current_organization,
          tos_agreement: form.tos_agreement,
          newsletter_notifications_at: form.newsletter_at,
          email_on_notification: true,
          accepted_tos_version: form.current_organization.tos_version,
          locale: form.current_locale,
          fiscal_code: form.fiscal_code
        )

        Decidim::MinorsAuth::Utils.run_cf_authorization(@user, form.fiscal_code)
      end

    end
  end
end