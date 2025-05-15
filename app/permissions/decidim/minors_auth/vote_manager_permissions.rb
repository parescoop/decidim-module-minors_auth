# frozen_string_literal: true

module Decidim
  module MinorsAuth
    class VoteManagerPermissions < Decidim::DefaultPermissions
      def permissions
        return Decidim::Admin::UserManagerPermissions.new(user, permission_action, context).permissions if user_manager?
        return permission_action unless user_can_edit?

        allow! if user.admin?
        allow! if user_can_edit? && permission_action.action == :vote_manager && organization == user.organization
        allow! if user_can_edit? && permission_action.subject == :admin_dashboard &&
          permission_action.action == :read
        allow! if user_can_edit? && permission_action.subject == :organization &&
          permission_action.action == :update && organization == user.organization


        permission_action
      end

      private

      def user_can_edit?
        user.admin? || vote_manager?
      end

      def vote_manager?
        user && !user.admin? && user.role?("vote_manager")
      end

      def user_manager?
        user && !user.admin? && user.role?("user_manager")
      end

      def organization
        @organization ||= context.fetch(:organization, nil) || context.fetch(:current_organization, nil)
      end
    end
  end
end
