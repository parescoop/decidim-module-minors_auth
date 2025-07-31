require 'decidim/minors_auth/utils'

module Decidim
  module MinorsAuth
    module CreateRegistrationOverride
      extend ActiveSupport::Concern

      included do
        alias_method :decidim_create_user, :create_user

        def create_user
          decidim_create_user
          @user.update(fiscal_code: form.fiscal_code)

          Decidim::MinorsAuth::Utils.run_cf_authorization(@user, form.fiscal_code)
        end

      end

    end
  end
end