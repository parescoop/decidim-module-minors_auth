Deface::Override.new(virtual_path: "decidim/devise/registrations/new",
                     name: "append-minors-fiscal-code",
                     insert_after: "erb:contains('f.text_field :name')") do
  '
    <%= f.text_field :fiscal_code, maxlength: 16 %>
    <%= f.text_field :fiscal_code_confirmation, maxlength: 16 %>
 '
end

Deface::Override.new(virtual_path: "decidim/devise/registrations/new",
                     name: "replace-title-sign-up",
                     sequence: { after: "change-title-minors-auth" },
                     surround_contents: "div.flex.justify-center") do
  '
    <%- if current_organization.users_registration_mode_minors? %>
      <h1 class="title-decorator my-12"><%= t("decidim.minors_auth.registrations.new.sign_up_minors") %></h1>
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
      <div class="login__info text-center mt-12">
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