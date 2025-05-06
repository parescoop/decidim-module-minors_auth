# replace federa message
Deface::Override.new(virtual_path: "decidim/devise/sessions/new",
                     name: "remove-federa-instructions-sessions-minors_auth",
                     sequence: { after: "append-instructions-sessions-federa" },
                     replace: "erb:contains('current_organization.sign_up_enabled? && current_organization.enabled_omniauth_providers.dig(:federa).present?')",
                     closing_selector: "erb:contains('elsif current_organization.sign_up_enabled?')") do
  '
          <% if current_organization.sign_up_enabled? && current_organization.users_registration_mode_minors? %>
            <p>
              <%= t("decidim.minors_auth.sessions.new.help", link: link_to(t("decidim.devise.registrations.new.sign_up").try(:downcase), new_user_registration_path)).html_safe %>
            </p>
          <% elsif current_organization.sign_up_enabled? %>
'
end


Deface::Override.new(virtual_path: "decidim/devise/sessions/new",
                     name: "remove-instructions-sessions-minors_auth",
                     disabled: defined?(Decidim::Federa),
                     remove: "erb:contains('if current_organization.sign_up_enabled?')",
                     closing_selector: "erb[silent]:contains('end')" )

Deface::Override.new(virtual_path: "decidim/devise/sessions/new",
                     name: "append-instructions-sessions-minors_auth",
                     disabled: defined?(Decidim::Federa),
                     insert_after: "erb:contains('current_organization.sign_in_enabled?')") do
  '
      <div class="login__info text-center mt-12">
        <% if current_organization.sign_up_enabled? && current_organization.users_registration_mode_minors? %>
          <p>
            <%= t("decidim.minors_auth.sessions.new.help", link: link_to(t("decidim.devise.registrations.new.sign_up").try(:downcase), new_user_registration_path)).html_safe %>
          </p>
        <% elsif current_organization.sign_up_enabled? %>
          <p>
            <%= t("decidim.devise.sessions.new.are_you_new?") %>
            <%= link_to t("decidim.devise.sessions.new.register"), new_user_registration_path %>
          </p>
        <% elsif current_organization.sign_in_enabled? %>
          <p>
            <%= t("decidim.devise.sessions.new.sign_up_disabled") %>
          </p>
        <% else %>
          <p>
            <%= t("decidim.devise.sessions.new.sign_in_disabled") %>
          </p>
        <% end %>
      </div>
'
end