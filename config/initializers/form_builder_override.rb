# Patch label impersonations

Decidim::AuthorizationFormBuilder.class_eval do

  private

  def input_field(name, type)
    return hidden_field(name) if name.to_s == "handler_name"
    return scopes_selector if name.to_s == "scope_id"

    case type
    when :date, :datetime, :time, :"decidim/attributes/localized_date"
      date_field name
    else
      text_field name, { label: I18n.t("decidim.authorization_handlers.cf_authorization_handler.#{name}")}
    end
  end

end