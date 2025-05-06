# frozen_string_literal: true

module Decidim
  module MinorsAuth
    # This is the engine that runs on the public interface of `MinorsAuth`.
    class AdminEngine < ::Rails::Engine
      isolate_namespace Decidim::MinorsAuth::Admin

      paths["db/migrate"] = nil
      paths["lib/tasks"] = nil

      routes do
        # Add admin engine routes here
        resources :minors_auth, only: [:edit, :update]
        match "/list/:type", to: "minors_auth#list", via: [:get], as: :minors_auth_list
        match "/check", to: "minors_auth#check", via: [:get], as: :minors_auth_check
        match "/check_add_cfs", to: "minors_auth#check_add_cfs", via: [:get], as: :minors_check_add_cfs
        match "/add_cfs", to: "minors_auth#add_cfs", via: [:get], as: :minors_add_cfs
        match "/vote", to: "minors_auth#vote", via: [:get], as: :minors_auth_vote
        match "/download/:type", to: "minors_auth#download", via: [:get], as: :minors_auth_download
        root to: "minors_auth#edit"
      end

      def load_seed
        nil
      end

      initializer "decidim_minors_auth.admin_mount_routes" do
        Decidim::Core::Engine.routes do
          mount Decidim::MinorsAuth::AdminEngine, at: "/admin", as: "decidim_admin_minors_auth"
        end
      end

      initializer "decidim_minors_auth.admin_menu" do
        Decidim.menu :admin_menu do |main_menu|
          if current_user.roles.include?("vote_manager")
            main_menu.remove_item(:edit_organization)
            setting = current_organization.minors_auth_setting ? current_organization.minors_auth_setting : current_organization.create_minors_auth_setting
            main_menu.add_item :vote_manager_settings,
                          I18n.t("menu.settings", scope: "decidim.admin"),
                          decidim_admin_minors_auth.edit_minors_auth_path(id: setting),
                          icon_name: "wrench",
                          position: 7,
                          if: allowed_to?(:update, :organization, organization: current_organization)
          end

        end
        Decidim.menu :admin_settings_menu do |menu|
          setting = current_organization.minors_auth_setting ? current_organization.minors_auth_setting : current_organization.create_minors_auth_setting
          menu.add_item :minors_auth_settings,
                        I18n.t("menu.minors_auth", scope: "decidim.admin"),
                        decidim_admin_minors_auth.edit_minors_auth_path(id: setting),
                        icon_name: "file-user-line",
                        position: 7,
                        if: allowed_to?(:update, :organization, {organization: current_organization}, [::Decidim::Admin::Permissions, Decidim::MinorsAuth::VoteManagerPermissions])
          if current_user.roles.include?("vote_manager")
            menu.remove_item(:privacy_settings)
            menu.remove_item(:edit_organization)
            menu.remove_item(:edit_organization_appearance)
            menu.remove_item(:edit_organization_homepage)
            menu.remove_item(:external_domain_whitelist)
          end
        end
      end

      initializer "decidim_minors_auth.add_permissions" do
        ::Decidim.config.user_roles << "vote_manager"
      end
    end
  end
end
