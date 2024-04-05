module Decidim
  module MinorsAuth
    module SkipFirstLogin
      extend ActiveSupport::Concern

      included do
        def first_login
          if unauthorized_methods.length == 1
            if unauthorized_methods.first.name == 'cf_authorization_handler'
              redirect_to decidim.root_path
            else
              redirect_to(
                action: :new,
                handler: unauthorized_methods.first.name,
                redirect_url: decidim.account_path
              )
            end
          else
            if unauthorized_methods.map(&:name).present? && unauthorized_methods.map(&:name).include?('cf_authorization_handler')
              redirect_to decidim.root_path
            end
          end
        end
      end
    end
  end
end
