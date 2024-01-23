class AddFiscalCodeToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :decidim_users, :fiscal_code, :string
  end
end
