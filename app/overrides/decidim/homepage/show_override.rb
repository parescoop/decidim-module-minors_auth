# remove edit link (todo: configure permission better instead)
Deface::Override.new(virtual_path: "decidim/homepage/show",
                     name: "remove-organization-edit-link-to-vote-manager",
                     replace: "erb:contains('edit_link')") do
  '
          <% if !(current_user && current_user.role?("vote_manager")) %>
              <% edit_link(
                decidim_admin.edit_organization_path,
                :update,
                :organization,
                organization: current_organization
              ) %>
          <% end %>
'
end