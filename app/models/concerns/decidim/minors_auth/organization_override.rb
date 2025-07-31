require 'decidim/minors_auth/organization_enum'

module Decidim
  module MinorsAuth
    module OrganizationOverride
      extend ActiveSupport::Concern

      included do

        include Decidim::MinorsAuth::OrganizationEnum
        has_one :minors_auth_setting, class_name: "Decidim::MinorsAuth::Setting", foreign_key: :decidim_organization_id, dependent: :destroy

        after_create :need_create_minors_auth_setting

        remove_enum("users_registration_mode")
        enum users_registration_mode: [:enabled, :existing, :disabled, :minors], _prefix: true

        def sign_up_enabled?
          users_registration_mode_enabled? || users_registration_mode_minors?
        end

        def sign_in_enabled?
          !users_registration_mode_disabled? || users_registration_mode_minors?
        end

        def need_create_minors_auth_setting
          self.create_minors_auth_setting
        end

      end
    end
  end
end