require 'decidim/minors_auth/utils'

module Decidim
  module MinorsAuth
    module UpdateAccountOverride

      def call
        @user.fiscal_code = @form.fiscal_code if @form.fiscal_code.present?
        super
        if @user&.valid?
          Decidim::MinorsAuth::Utils.run_cf_authorization(@user, @user.fiscal_code)
        end
      end

    end
  end
end
