module Decidim
  class Organization


    def sign_up_enabled?
      users_registration_mode_enabled? || users_registration_mode_minors?
    end

    def sign_in_enabled?
      !users_registration_mode_disabled? || users_registration_mode_minors?
    end


  end
end