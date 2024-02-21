module Decidim
  module MinorsAuth
    class Setting < Decidim::ApplicationRecord
      self.table_name = "decidim_minors_auth_settings"

      include Decidim::HasUploadValidations

      belongs_to :organization, foreign_key: :decidim_organization_id, class_name: "Decidim::Organization"

      include Decidim::Resourceable
      has_one_attached :cf_residenti_file
      has_one_attached :cf_non_residenti_file
      has_one_attached :cf_offline_votes_file
      validates_upload :cf_residenti_file, uploader: Decidim::AttachmentUploader
      validates_upload :cf_non_residenti_file, uploader: Decidim::AttachmentUploader
      validates_upload :cf_offline_votes_file, uploader: Decidim::AttachmentUploader

    end
  end
end