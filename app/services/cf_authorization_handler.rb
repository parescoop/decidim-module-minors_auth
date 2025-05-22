# frozen_string_literal: true
require "digest/md5"

class CfAuthorizationHandler < Decidim::AuthorizationHandler
  include ActionView::Helpers::SanitizeHelper

  AVAILABLE_GENDERS = %w(man woman non_binary)

  attribute :document_number, String
  attribute :document_type, Symbol
  attribute :scope_id, Integer
  attribute :date_of_birth, Date
  attribute :gender, String

  attribute :education_type, Symbol

  attribute :allow_data, Integer
  attribute :intro_text, String

  validate :verify_fiscal_code

  def metadata
    super.merge(
      gender: document_number[9, 2].to_i > 40 ? 'woman' : 'man',
      age: birth_date,
      fiscal_code: document_number&.upcase,
    )
  end

  def birth_date
    century = document_number[6..7].to_i < ((Date.today).year % 100) ? '20' : '19' rescue '19'
    v = Date.parse("#{century}#{document_number[6..7]}-#{"%02d" % Decidim::User::MONTHS[document_number[8].chr.try(:upcase)]}-#{"%02d" % (document_number[9..10]).to_i}") rescue nil
    v = Date.parse("#{century}#{document_number[6..7]}-#{"%02d" % Decidim::User::MONTHS[document_number[8].chr.try(:upcase)]}-#{"%02d" % (document_number[9..10].to_i - 40).to_i}") rescue nil if v.nil?
    v
  end

  def unique_id
    Digest::MD5.hexdigest(
      "#{document_number&.upcase}-#{Rails.application.secrets.secret_key_base}"
    )
  end

  private

  def verify_fiscal_code
    if user.organization.users.where(fiscal_code: document_number&.upcase).where.not(id: user.try(:id)).present? && document_number.present?
      errors.add(:document_number, I18n.t(".generic_error2", scope: 'decidim.authorization_handlers.cf_authorization_handler.errors'))
      return false
    end

    auts = Decidim::Authorization.where(user: user, name: 'cf_authorization_handler')
    if auts.present? && !auts.map { |a| a.metadata.try(:[], "fiscal_code") }.include?(document_number&.upcase)
      errors.add(:document_number, I18n.t(".generic_error3", scope: 'decidim.authorization_handlers.cf_authorization_handler.errors'))
      return false
    end

    auts2 = Decidim::Authorization.where(name: 'cf_authorization_handler').where.not(id: user.try(:id)).select { |a| a.metadata.try(:[], "fiscal_code") == document_number&.upcase }
    if auts2.present? && !auts2.map { |a| a.user }.include?(user)
      errors.add(:document_number, I18n.t(".generic_error2", scope: 'decidim.authorization_handlers.cf_authorization_handler.errors'))
      return false
    end

    if document_number.blank?
      errors.add(:document_number, I18n.t(".generic_error", scope: 'decidim.authorization_handlers.cf_authorization_handler.errors'))
    else
      document_number.upcase!
      settings = user.organization.minors_auth_setting
      cf_residenti_list = settings.cf_residenti
      cf_non_residenti_list = settings.cf_non_residenti
      cf_offline_votes_list = settings.cf_offline_votes

      if !cf_residenti_list.include?(document_number) && !cf_non_residenti_list.include?(document_number)
        errors.add(:document_number, I18n.t(".not_in_list", scope: 'decidim.authorization_handlers.cf_authorization_handler.errors'))
      end

      if cf_offline_votes_list.include?(document_number)
        errors.add(:document_number, I18n.t(".already_voted", scope: 'decidim.authorization_handlers.cf_authorization_handler.errors'))
      end
    end
  end

end
