class AddComponentIdToMinorsSettings < ActiveRecord::Migration[6.0]
  def change
    add_column :decidim_minors_auth_settings, :component_id, :string
  end
end
