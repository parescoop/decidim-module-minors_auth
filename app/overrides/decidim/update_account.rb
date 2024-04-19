require 'decidim/minors_auth/utils'

module Decidim
  class UpdateAccount

    def call
      return broadcast(:invalid) unless @form.valid?

      @user.fiscal_code = @form.fiscal_code if @form.fiscal_code.present?
      update_personal_data
      update_avatar
      update_password

      if @user.valid?
        @user.save!
        notify_followers
        Decidim::MinorsAuth::Utils.run_cf_authorization(@user, @user.fiscal_code)
        broadcast(:ok, @user.unconfirmed_email.present?)
      else
        @form.errors.add :avatar, @user.errors[:avatar] if @user.errors.has_key? :avatar
        broadcast(:invalid)
      end
    end

  end
end
