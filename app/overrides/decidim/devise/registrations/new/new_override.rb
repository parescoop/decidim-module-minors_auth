Deface::Override.new(virtual_path: "decidim/devise/registrations/new",
                     name: "append-minors-fiscal-code",
                     insert_after: "div.user-nickname") do
  '
            <div class="field fiscal-code">
              <%= f.text_field :fiscal_code, maxlength: 16 %>
            </div>
            <div class="field fiscal-code-confirmation">
              <%= f.text_field :fiscal_code_confirmation, maxlength: 16 %>
            </div>
'
end

Deface::Override.new(virtual_path: "decidim/devise/registrations/new",
                     name: "remove-instructions-federa",
                     sequence: { after: "change-title-minors-auth" },
                     surround_contents: "div.row.collapse div.row.collapse div.page-title") do
  '
    <%- if current_organization.users_registration_mode_minors? %>
      <h1><%= t("decidim.minors_auth.registrations.new.sign_up_minors") %></h1>
    <% else %>
      <%= render_original %>
    <% end %>
  '
end

Deface::Override.new(virtual_path: "decidim/devise/registrations/new",
                     name: "append-instructions-minors_auth",
                     sequence: { after: "append-instructions-federa" },
                     insert_before: "erb:contains('decidim_form_for')") do
  '
    <%- if current_organization.users_registration_mode_minors? %>
      <div class="columns large-10 large-centered text-center page-title">
        <p>
          <%= t("decidim.minors_auth.registrations.new.help", link: link_to(t("decidim.devise.registrations.new.sign_up").try(:downcase), new_user_registration_path)).html_safe %>
        </p>
      </div>
    <% end %>
'
end

Deface::Override.new(virtual_path: "decidim/devise/registrations/new",
                     name: "remove-federa-instructions-minors_auth",
                     sequence: { after: "append-instructions-federa" },
                     remove: "erb:contains('if current_organization.enabled_omniauth_providers.dig(:federa).present?')",
                     closing_selector: "erb:contains('end')")