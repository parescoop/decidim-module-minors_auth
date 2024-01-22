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
        # resources :minors_auth do
        #   collection do
        #     resources :exports, only: [:create]
        #   end
        # end
        # root to: "minors_auth#index"
      end

      def load_seed
        nil
      end
    end
  end
end
