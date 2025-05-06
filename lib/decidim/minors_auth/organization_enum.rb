module Decidim
  module MinorsAuth
    module OrganizationEnum

      extend ActiveSupport::Concern

      class_methods do
        # base.class_eval do

          def remove_enum(enum_name)
            enum_keys = send(enum_name.pluralize).keys
            singleton_class.remove_method :"#{enum_name.pluralize}" if singleton_class.method_defined?(:"#{enum_name.pluralize}")
            self.defined_enums = defined_enums.except(enum_name)
            enum_keys.each do |enum_key|
              send(:_enum_methods_module).remove_method(:"#{enum_name}_#{enum_key}?") if send(:_enum_methods_module) && send(:_enum_methods_module).method_defined?(:"#{enum_name}_#{enum_key}?")
              send(:_enum_methods_module).remove_method(:"#{enum_name}_#{enum_key}!") if send(:_enum_methods_module) && send(:_enum_methods_module).method_defined?(:"#{enum_name}_#{enum_key}!")
              singleton_class.remove_method(:"#{enum_name}_#{enum_key}") if singleton_class.method_defined?(:"#{enum_name}_#{enum_key}")
              singleton_class.remove_method(:"not_#{enum_name}_#{enum_key}") if singleton_class.method_defined?(:"not_#{enum_name}_#{enum_key}")
            end
          end

        # end
      end
    end
  end
end