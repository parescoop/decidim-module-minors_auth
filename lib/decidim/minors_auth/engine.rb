# frozen_string_literal: true

require "rails"
require "decidim/core"

module Decidim
  module MinorsAuth
    # This is the engine that runs on the public interface of minors_auth.
    class Engine < ::Rails::Engine
      isolate_namespace Decidim::MinorsAuth

      initializer "decidim_minors_auth.overrides", after: "decidim.action_controller" do
        config.to_prepare do
          Decidim::Verifications::AuthorizationsController.include(Decidim::MinorsAuth::SkipFirstLogin)
        end
      end

      routes do
        devise_scope :user do
          match(
            "/users/sign_up",
            to: "registrations#new",
            via: [:get]
          )
          match(
            "/users",
            to: "registrations#create",
            via: [:post]
          )
        end
      end

      initializer "decidim_minors_auth.webpacker.assets_path" do
        Decidim.register_assets_path File.expand_path("app/packs", root)
      end

      initializer "decidim_privacy.register_icons" do
        Decidim.icons.register(name: "wrench", icon: "settings-2-fill", category: "admin", description: "", engine: :decidim_minors_auth)
        Decidim.icons.register(name: "info", icon: "information-fill", category: "admin", description: "", engine: :decidim_minors_auth)
        Decidim.icons.register(name: "file-user-line", icon: "file-user-line", category: "admin", description: "", engine: :decidim_minors_auth)
      end

      initializer "decidim_minors_auth.mount_routes", before: :add_routing_paths do
        Decidim::Core::Engine.routes.prepend do
          mount Decidim::MinorsAuth::Engine => "/"
        end
      end

      overrides = "#{Decidim::MinorsAuth::Engine.root}/app/overrides"
      config.to_prepare do
        Rails.autoloaders.main.ignore(overrides)
        Dir.glob("#{overrides}/**/*_override.rb").each do |override|
          load override
        end
      end
    end
  end
end
