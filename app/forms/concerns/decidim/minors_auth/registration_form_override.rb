module Decidim
  module MinorsAuth
    module RegistrationFormOverride
      extend ActiveSupport::Concern

      included do

        FORMAT_NO_CHECK_DIGIT = /([A-Z]{6})([\dL-V]{2})([ABCDEHLMPRST])([\dL-V]{2})([A-Z][\dL-V]{3})/
        FORMAT = /#{FORMAT_NO_CHECK_DIGIT}([A-Z])/

        MONTHS = {
          'A' => 1, 'B' => 2, 'C' => 3, 'D' => 4,
          'E' => 5, 'H' => 6, 'L' => 7, 'M' => 8,
          'P' => 9, 'R' => 10, 'S' => 11, 'T' => 12
        }

        attribute :fiscal_code, String
        attribute :fiscal_code_confirmation, String

        validates :fiscal_code, presence: true
        validates :fiscal_code_confirmation, presence: true

        validates :fiscal_code, confirmation: { message: I18n.t("decidim.devise.failure.fiscal_code_confirmation_message") }
        validate :valid_fiscal_code
        validate :minor_fiscal_code

        validate :fiscal_code_unique_in_organization

        def before_validation
          fiscal_code.upcase! if fiscal_code.present?
          fiscal_code_confirmation.upcase! if fiscal_code_confirmation.present?
          super
        end

        private

        def fiscal_code_unique_in_organization
          errors.add :fiscal_code, :taken if valid_users.find_by(fiscal_code: fiscal_code, organization: current_organization).present?
        end

        def valid_fiscal_code
          errors.add :fiscal_code, I18n.t("decidim.devise.failure.invalid_fiscal_code") unless fiscal_code =~ FORMAT
        end

        def minor_fiscal_code
          if current_organization.users_registration_mode_minors?
            errors.add :fiscal_code, I18n.t("decidim.devise.failure.registration_reserved_minor") unless birth_date && (birth_date < (Time.now - 16.years) && birth_date > (Time.now - 18.years))
          else
            errors.add :fiscal_code, I18n.t("decidim.devise.failure.registration_reserved_major") unless birth_date && (birth_date < (Time.now - 16.years))
          end
        end

        def birth_date
          century = fiscal_code[6..7].to_i < ((Date.today).year % 100) ? '20' : '19' rescue '19'
          v = Date.parse("#{century}#{fiscal_code[6..7]}-#{"%02d" % MONTHS[fiscal_code[8].chr.try(:upcase)]}-#{"%02d" % (fiscal_code[9..10]).to_i}") rescue nil
          v = Date.parse("#{century}#{fiscal_code[6..7]}-#{"%02d" % MONTHS[fiscal_code[8].chr.try(:upcase)]}-#{"%02d" % (fiscal_code[9..10].to_i - 40).to_i}") rescue nil if v.nil?
          v
        end

      end
    end
  end
end