# frozen_string_literal: true

require "rails"
require "decidim/core"

module Decidim
  module MinorsAuth
    # This is the engine that runs on the public interface of minors_auth.
    class Engine < ::Rails::Engine
      isolate_namespace Decidim::MinorsAuth

      routes do
        # Add engine routes here
        # resources :minors_auth
        # root to: "minors_auth#index"
      end

      initializer "MinorsAuth.webpacker.assets_path" do
        Decidim.register_assets_path File.expand_path("app/packs", root)
      end
    end
  end
end
