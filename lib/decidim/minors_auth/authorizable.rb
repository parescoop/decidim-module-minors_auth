require 'decidim/minors_auth/utils'

Warden::Manager.after_authentication do |record, warden, options|

  settings = record.organization.minors_auth_setting rescue nil
  Decidim::MinorsAuth::Utils.run_cf_authorization(record, record.fiscal_code) if settings
end