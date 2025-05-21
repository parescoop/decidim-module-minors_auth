module Decidim
  module MinorsAuth
    module Admin
      class MinorsAuthForm < Decidim::Form
        include ActiveModel::Validations::Callbacks

        FORMAT_NO_CHECK_DIGIT = /([A-Z]{6})([\dL-V]{2})([ABCDEHLMPRST])([\dL-V]{2})([A-Z][\dL-V]{3})/
        FORMAT = /#{FORMAT_NO_CHECK_DIGIT}([A-Z])/

        MONTHS = {
          'A' => 1, 'B' => 2, 'C' => 3, 'D' => 4,
          'E' => 5, 'H' => 6, 'L' => 7, 'M' => 8,
          'P' => 9, 'R' =>10, 'S' =>11, 'T' => 12
        }

        before_validation :before_validation

        attribute :cf_residenti,                  Array[String]
        attribute :cf_residenti_file
        attribute :cf_non_residenti,              Array[String]
        attribute :cf_non_residenti_file
        attribute :cf_offline_votes,              Array[String]
        attribute :cf_offline_votes_file
        attribute :vote_start_at,                 Date
        attribute :vote_end_at,                   Date
        attribute :component_id,                  String

        attribute :search_authorization
        attribute :add_city_user_cf
        attribute :add_resident_cf

        validate :cf_validate!
        validates :vote_start_at, :vote_end_at, presence: true

        def cf_validate!
          validate_field!("cf_residenti")
          validate_field!("cf_non_residenti")
          validate_field!("cf_offline_votes")
        end

        def before_validation
          self.cf_residenti = CSV.read(cf_residenti_file).flatten if cf_residenti_file.present?
          self.cf_non_residenti = CSV.read(cf_non_residenti_file).flatten if cf_non_residenti_file.present?
          self.cf_offline_votes = CSV.read(cf_offline_votes_file).flatten if cf_offline_votes_file.present?
        end


        private

        def validate_field!(field_name)
          current_cfs = send(field_name).map(&:upcase).map(&:strip).reject(&:blank?)
          cf_residenti_invalid = []
          current_cfs.each do |fiscal_code|
            cf_residenti_invalid << fiscal_code unless fiscal_code.match(FORMAT)
          end

          if cf_residenti_invalid.present?
            errors.add :"#{field_name}", I18n.t("decidim.devise.failure.invalid_fiscal_code_list", list: cf_residenti_invalid.join(', '))
          else
            send("#{field_name}=", send("#{field_name}_file").present? ? current_cfs : context[:setting].send("#{field_name}"))
          end
        end
      end
    end
  end
end
