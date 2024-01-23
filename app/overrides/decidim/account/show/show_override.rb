Deface::Override.new(virtual_path: "decidim/account/show",
                     name: "append-fiscal-code-to-profile",
                     insert_before: "erb:contains('f.email_field :email')") do
  "
  <%= f.text_field :fiscal_code, disabled: true %>
  "
end