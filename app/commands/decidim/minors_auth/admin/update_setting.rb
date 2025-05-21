module Decidim
  module MinorsAuth
    module Admin
      class UpdateSetting < Decidim::Command
        def initialize(form, setting, user)
          @form = form
          @setting = setting
          @user = user
        end

        def call
          return broadcast(:invalid) if form.invalid?

          transaction do
            update_setting!
          end

          broadcast(:ok, setting)
        end

        private

        attr_reader :form, :setting

        def update_setting!
          setting.update!(
            vote_start_at: form.vote_start_at,
            vote_end_at: form.vote_end_at,
            component_id: form.component_id,
            cf_residenti: form.cf_residenti,
            cf_residenti_file: form.cf_residenti_file,
            cf_non_residenti: form.cf_non_residenti,
            cf_non_residenti_file: form.cf_non_residenti_file,
            cf_offline_votes: form.cf_offline_votes,
            cf_offline_votes_file: form.cf_offline_votes_file,
          )
        end
      end
    end
  end
end
