module Decidim
  module MinorsAuth
    module UserOverride
      extend ActiveSupport::Concern

      included do

        before_update :remove_fiscal_code

        MONTHS = {
          'A' => 1, 'B' => 2, 'C' => 3, 'D' => 4,
          'E' => 5, 'H' => 6, 'L' => 7, 'M' => 8,
          'P' => 9, 'R' => 10, 'S' => 11, 'T' => 12
        }

        def valid_for_authentication?
          if self.respond_to?(:fiscal_code) && self.fiscal_code.present? && organization && organization.respond_to?(:users_registration_mode_minors?)
            return false if !admin? && (organization.users_registration_mode_minors? && !minor_fiscal_code)
          end
          block_given? ? yield : true
        end

        def minor_fiscal_code
          if organization.users_registration_mode_minors?
            birth_date && (birth_date < (Time.now - 16.years) && birth_date > (Time.now - 18.years))
          else
            birth_date && (birth_date < (Time.now - 16.years))
          end
        end

        def birth_date
          century = fiscal_code[6..7].to_i < ((Date.today).year % 100) ? '20' : '19' rescue '19'
          v = Date.parse("#{century}#{fiscal_code[6..7]}-#{"%02d" % MONTHS[fiscal_code[8].chr.try(:upcase)]}-#{"%02d" % (fiscal_code[9..10]).to_i}") rescue nil
          v = Date.parse("#{century}#{fiscal_code[6..7]}-#{"%02d" % MONTHS[fiscal_code[8].chr.try(:upcase)]}-#{"%02d" % (fiscal_code[9..10].to_i - 40).to_i}") rescue nil if v.nil?
          v
        end

        def unauthenticated_message
          organization.respond_to?(:users_registration_mode_minors?) && organization.users_registration_mode_minors? && !minor_fiscal_code ? :invalid_due_fiscal_code : :invalid
        end

        def remove_fiscal_code
          self.fiscal_code = "" if self.deleted_at.present?
        end
      end
    end
  end
end