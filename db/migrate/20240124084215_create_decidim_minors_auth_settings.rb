class CreateDecidimMinorsAuthSettings < ActiveRecord::Migration[6.0]
  def up
    create_table :decidim_minors_auth_settings do |t|
      t.references :decidim_organization, null: false, foreign_key: true, index: { name: "decidim_minors_auth_setting_organization" }
      t.date :vote_start_at
      t.date :vote_end_at
      t.string :cf_residenti, array: true, default: []
      t.string :cf_residenti_file
      t.string :cf_non_residenti, array: true, default: []
      t.string :cf_non_residenti_file
      t.string :cf_offline_votes, array: true, default: []
      t.string :cf_offline_votes_file
    end

    Decidim::Organization.all.each do |o|
      o.create_minors_auth_setting
    end
  end

  def down
    drop_table :decidim_minors_auth_settings
  end
end
