module Decidim
  class User

    def valid_for_authentication?
      if self.respond_to?(:fiscal_code) && self.fiscal_code.present? && organization && organization.respond_to?(:users_registration_mode_minors?)
        return false if !admin? && (organization.users_registration_mode_minors? && !minor_fiscal_code)
      end
      block_given? ? yield : true
    end

    def minor_fiscal_code
      birth_date && (birth_date < (Time.now - 16.years) && birth_date > (Time.now - 18.years))
    end

    def birth_date
      Date.parse("#{fiscal_code[6..7]}-#{"%02d" % Decidim::AccountForm::MONTHS[fiscal_code[8].chr]}-#{"%02d" % fiscal_code[9..10]}") rescue nil
    end

    def unauthenticated_message
      organization.respond_to?(:users_registration_mode_minors?) && organization.users_registration_mode_minors? && !minor_fiscal_code ? :invalid_due_fiscal_code : :invalid
    end

  end
end