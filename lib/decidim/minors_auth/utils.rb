module Decidim
  module MinorsAuth
    module Utils

      def run_cf_authorization(user, fiscal_code)
        handler = Decidim::AuthorizationHandler.handler_for('cf_authorization_handler', { user: user, document_number: fiscal_code})
        if handler && handler.valid?
          authorization = Decidim::Authorization.find_or_initialize_by(
            user: handler.user,
            name: handler.handler_name
          )
          authorization.attributes = {
            unique_id: handler.unique_id,
            metadata: handler.metadata
          }
          authorization.save

          authorization.grant! unless authorization.granted?
        elsif handler && handler.invalid?
          Decidim::Authorization.where(user: user, unique_id: handler.unique_id).destroy_all
        end
        handler
      end

      extend self

    end
  end
end