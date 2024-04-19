Deface::Override.new(virtual_path: "decidim/account/show",
                     name: "append-fiscal-code-to-profile",
                     insert_before: "erb:contains('f.email_field :email')") do
  "
  <%= f.text_field :fiscal_code, value: f.object.fiscal_code || current_user.fiscal_code, disabled: (f.object.fiscal_code.present? || current_user.fiscal_code) && !f.object.errors[:fiscal_code].present?%>
  "
end