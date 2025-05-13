# frozen_string_literal: true

module Decidim
  module MinorsAuth
    module Verification
      # This is an engine that performs user authorization.
      class Engine < ::Rails::Engine
        isolate_namespace Decidim::MinorsAuth::Verification

        paths["db/migrate"] = nil
        paths["lib/tasks"] = nil

        routes do
          resource :authorizations, only: [:new, :edit], as: :authorization

          root to: "authorizations#new"
        end

        initializer "decidim_minors_auth.verification_workflow", after: :load_config_initializers do
          Decidim::Verifications.register_workflow(:cf_authorization_handler) do |workflow|
            workflow.engine = Decidim::MinorsAuth::Verification::Engine
            workflow.form = "CfAuthorizationHandler"
            def workflow.type
              'multistep'
            end
            workflow.expires_in = 0.minutes
            workflow.renewable = false
          end
        end

      end
    end
  end
end