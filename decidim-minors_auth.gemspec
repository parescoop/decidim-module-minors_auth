# frozen_string_literal: true

$LOAD_PATH.push File.expand_path("lib", __dir__)

require "decidim/minors_auth/version"

Gem::Specification.new do |s|
  s.version = Decidim::MinorsAuth.version
  s.authors = ["Lorenzo Angelone"]
  s.email = ["l.angelone@kapusons.it"]
  s.license = "AGPL-3.0"
  s.homepage = "https://github.com/parescoop/decidim-module-minors_auth"
  s.required_ruby_version = ">= 3.1.1"

  s.name = "decidim-minors_auth"
  s.summary = "A decidim Minors Auth module"
  s.description = "A module to allow authentication for minors between 16 and 18 years old with verification of the italian fiscal code."

  s.files = Dir["{app,config,lib}/**/*", "LICENSE-AGPLv3.txt", "Rakefile", "README.md"]

  s.add_dependency "decidim-core", "~> #{Decidim::MinorsAuth.version}"
  s.add_dependency "deface", '~> 1.9.0'
end
