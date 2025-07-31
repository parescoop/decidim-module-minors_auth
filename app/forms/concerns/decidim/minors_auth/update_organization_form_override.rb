module Decidim
  module MinorsAuth
    module UpdateOrganizationFormOverride
      extend ActiveSupport::Concern

      included do
        _validators.delete(:users_registration_mode)
        callback_to_remove = _validate_callbacks.find do |callback|
          # esempio: callback che usa un validator presence su :title
          callback.raw_filter.is_a?(ActiveModel::Validations::InclusionValidator) &&
            callback.raw_filter.attributes.include?(:users_registration_mode)
        end
        _validate_callbacks.delete(callback_to_remove) if callback_to_remove

        validates :users_registration_mode, inclusion: {
          in: Decidim::Organization.users_registration_modes, prepend: true
        }
      end
    end
  end
end