# frozen_string_literal: true

base_path = File.expand_path("..", __dir__)

Decidim::Webpacker.register_path("#{base_path}/app/packs")
Decidim::Webpacker.register_entrypoints(
  decidim_minors_auth: "#{base_path}/app/packs/entrypoints/decidim_minors_auth.js"
)
# Decidim::Webpacker.register_stylesheet_import("stylesheets/decidim/minors_auth/minors_auth")
# Decidim::Webpacker.register_stylesheet_import("stylesheets/decidim/minors_auth/admin/application", group: :admin)