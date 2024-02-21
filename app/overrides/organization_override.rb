module Decidim
  class Organization

    has_one :minors_auth_setting, class_name: "Decidim::MinorsAuth::Setting", foreign_key: :decidim_organization_id, dependent: :destroy

    after_create :need_create_minors_auth_setting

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