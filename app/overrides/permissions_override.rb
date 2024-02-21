# frozen_string_literal: true

module Decidim
  module Admin
    class Permissions

      private

      def vote_manager?
        user && !user.admin? && user.role?("vote_manager")
      end

      def organization_update?
        (permission_action.subject == :organization && permission_action.action == :update)
      end

      # OVERRIDE
      def read_admin_dashboard_action?
        return if !((permission_action.subject == :admin_dashboard && permission_action.action == :read) || organization_update?)

        return user_manager_permissions if user_manager? && !organization_update?
        return vote_manager_permissions if vote_manager?

        toggle_allow(user.admin? || space_allows_admin_access_to_current_action?)
      end

      def vote_manager_permissions
        Decidim::MinorsAuth::VoteManagerPermissions.new(user, permission_action, context).permissions
      end

    end
  end
end
