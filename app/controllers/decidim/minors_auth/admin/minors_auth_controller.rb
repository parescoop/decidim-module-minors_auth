module Decidim
  module MinorsAuth
    module Admin
      class MinorsAuthController < MinorsAuth::Admin::ApplicationController
        layout "decidim/admin/settings"

        before_action :cfs, only: [:download, :list]

        register_permissions(::Decidim::Admin::ApplicationController,
                             Decidim::MinorsAuth::VoteManagerPermissions)

        def edit
          enforce_permission_to :vote_manager, :organization, organization: current_organization
          #enforce_permission_to :update, :admin_setting, setting: current_setting
          @form = form(MinorsAuthForm).from_model(current_setting, setting: current_setting)
        end

        def update
          enforce_permission_to :vote_manager, :organization, setting: current_setting
          @form = form(MinorsAuthForm).from_params(params, setting: current_setting)

          UpdateSetting.call(@form, current_setting, current_user) do
            on(:ok) do
              flash[:notice] = I18n.t("minors_auth.update.success", scope: "decidim.minors_auth.admin")
              redirect_to decidim_admin_minors_auth.edit_minors_auth_path(id: current_setting)
            end

            on(:invalid) do
              flash.now[:alert] = I18n.t("minors_auth.update.error", scope: "decidim.minors_auth.admin")
              render :edit
            end
          end
        end

        def list
          enforce_permission_to :vote_manager, :organization, setting: current_setting
          render :list, layout: false
        end

        def check
          enforce_permission_to :vote_manager, :organization, setting: current_setting
          if current_setting.vote_start_at.present? && current_setting.vote_end_at.present?
            @current_cf = params[:fiscal_code].try(:upcase)
            handler = Decidim::AuthorizationHandler.handler_for("cf_authorization_handler", { user: current_user, document_number: @current_cf })
            @auths = Decidim::Authorization.where(unique_id: handler.unique_id).pluck(:decidim_user_id)
            if current_setting.component_id.present?
              c = Decidim::Component.find(current_setting.component_id)
              survey = Decidim::Surveys::Survey.find_by(component: c)
              questionnaire = Decidim::Forms::Questionnaire.find_by(questionnaire_for: survey)
              @votes = questionnaire.answers.where(user: @auths & Decidim::User.where(fiscal_code: @current_cf).ids, created_at: current_setting.vote_start_at.to_datetime.beginning_of_day..current_setting.vote_end_at.to_datetime.end_of_day)
            else
              @votes = Decidim::Budgets::Order.where(decidim_user_id: @auths, checked_out_at: current_setting.vote_start_at.to_datetime.beginning_of_day..current_setting.vote_end_at.to_datetime.end_of_day)
            end
            @votes_offline = current_setting.cf_offline_votes.include?(@current_cf)
          end
          render :check, layout: false
        end

        def vote
          enforce_permission_to :vote_manager, :organization, setting: current_setting
          @current_cf = params[:fiscal_code].try(:upcase)
          handler = Decidim::AuthorizationHandler.handler_for("cf_authorization_handler", { user: current_user, document_number: @current_cf })
          @auths = Decidim::Authorization.where(unique_id: handler.unique_id)
          @auths.destroy_all
          current_setting.cf_offline_votes << @current_cf
          current_setting.save
          flash[:notice] = I18n.t("minors_auth.check.vote_confirmed", scope: "decidim.minors_auth.admin")
          redirect_to decidim_admin_minors_auth.edit_minors_auth_path(id: current_setting)
        end

        def download
          enforce_permission_to :vote_manager, :organization, setting: current_setting
          if params[:type] == "pending_users"
            pending_votes = Decidim::Budgets::Order.where(:checked_out_at => nil, created_at: current_setting.vote_start_at.to_datetime.beginning_of_day..current_setting.vote_end_at.to_datetime.end_of_day).pluck(:decidim_user_id).uniq
            send_data CSV.generate(write_headers: false) { |csv| Decidim::User.where(id: pending_votes).each { |a| csv << [a.email, a.name] } }, type: 'text/csv; charset=utf-8; header=present', disposition: "attachment; filename=#{params[:type]}.csv"
          else
            send_data CSV.generate(write_headers: false) { |csv| @cfs.each { |a| csv << [a] } }, type: 'text/csv; charset=utf-8; header=present', disposition: "attachment; filename=#{params[:type]}.csv"
          end
        end

        def check_add_cfs
          enforce_permission_to :vote_manager, :organization, setting: current_setting
          @current_cf = params[:fiscal_code].try(:upcase) || ""
          render :check_add_cfs, layout: false
        end

        def add_cfs
          enforce_permission_to :vote_manager, :organization, setting: current_setting
          @current_cf = params[:fiscal_code].try(:upcase) || ""
          if @current_cf.present? && valid_cf?(@current_cf) && current_setting.update(params[:type] => cfs + [@current_cf])
            flash[:notice] = I18n.t("minors_auth.check.cf_saved", scope: "decidim.minors_auth.admin")
            redirect_to decidim_admin_minors_auth.edit_minors_auth_path(id: current_setting)
          else
            flash[:error] = I18n.t("minors_auth.check.cf_not_saved", scope: "decidim.minors_auth.admin")
            redirect_to decidim_admin_minors_auth.edit_minors_auth_path(id: current_setting)
          end
        end

        def current_setting
          @current_setting ||= current_organization.minors_auth_setting
        end
        helper_method :current_setting

        def cfs
          return if params[:type] == "pending_users"
          @cfs ||= current_setting.send(params[:type])
        end

        def valid_cf?(cf)
          cf =~ Decidim::AccountForm::FORMAT
        end

      end
    end
  end
end