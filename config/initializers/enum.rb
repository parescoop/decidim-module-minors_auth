require 'active_record'

ActiveRecord::Enum.module_eval do

  def enum(definitions)
    klass = self
    enum_prefix = definitions.delete(:_prefix)
    enum_suffix = definitions.delete(:_suffix)
    enum_scopes = definitions.delete(:_scopes)
    definitions[:users_registration_mode] << :minors if definitions[:users_registration_mode] && !definitions[:users_registration_mode].include?(:minors)
    definitions.each do |name, values|
      assert_valid_enum_definition_values(values)
      # statuses = { }
      enum_values = ActiveSupport::HashWithIndifferentAccess.new
      name = name.to_s

      # def self.statuses() statuses end
      detect_enum_conflict!(name, name.pluralize, true)
      singleton_class.define_method(name.pluralize) { enum_values }
      defined_enums[name] = enum_values

      detect_enum_conflict!(name, name)
      detect_enum_conflict!(name, "#{name}=")

      attr = attribute_alias?(name) ? attribute_alias(name) : name
      decorate_attribute_type(attr, :enum) do |subtype|
        ActiveRecord::Enum::EnumType.new(attr, enum_values, subtype)
      end

      _enum_methods_module.module_eval do
        pairs = values.respond_to?(:each_pair) ? values.each_pair : values.each_with_index
        value_method_names = []
        pairs.each do |label, value|
          if enum_prefix == true
            prefix = "#{name}_"
          elsif enum_prefix
            prefix = "#{enum_prefix}_"
          end
          if enum_suffix == true
            suffix = "_#{name}"
          elsif enum_suffix
            suffix = "_#{enum_suffix}"
          end

          value_method_name = "#{prefix}#{label}#{suffix}"
          value_method_names << value_method_name
          enum_values[label] = value
          label = label.to_s

          # def active?() status == "active" end
          klass.send(:detect_enum_conflict!, name, "#{value_method_name}?")
          define_method("#{value_method_name}?") { self[attr] == label }

          # def active!() update!(status: 0) end
          klass.send(:detect_enum_conflict!, name, "#{value_method_name}!")
          define_method("#{value_method_name}!") { update!(attr => value) }

          # scope :active, -> { where(status: 0) }
          # scope :not_active, -> { where.not(status: 0) }
          if enum_scopes != false
            klass.send(:detect_enum_conflict!, name, value_method_name, true)
            klass.scope value_method_name, -> { where(attr => value) }

            klass.send(:detect_enum_conflict!, name, "not_#{value_method_name}", true)
            klass.scope "not_#{value_method_name}", -> { where.not(attr => value) }
          end
        end
        klass.send(:detect_negative_enum_conditions!, value_method_names) if enum_scopes != false
      end
      enum_values.freeze
    end
  end

end