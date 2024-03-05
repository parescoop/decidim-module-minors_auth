# frozen_string_literal: true

require 'deface'
begin
  require 'decidim/federa'
rescue LoadError
end

require "decidim/minors_auth/admin"
require "decidim/minors_auth/engine"
require "decidim/minors_auth/admin_engine"
require "decidim/minors_auth/verification/engine"
require "decidim/minors_auth/authorizable"

module Decidim

  module MinorsAuth
  end
end
