Deface::Override.new(virtual_path: "decidim/devise/registrations/new",
                     name: "append-minors-fiscal-code",
                     insert_after: "div.user-nickname") do
  '
            <div class="field fiscal-code">
              <%= f.text_field :fiscal_code, maxlength: 16 %>
            </div>
'
end