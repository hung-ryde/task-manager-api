class User < ApplicationRecord
  has_many :owned_projects,
    class_name: "Project",
    foreign_key: :owner_id,
    inverse_of: :owner,
    dependent: :restrict_with_error
  has_many :assigned_tasks,
    class_name: "Task",
    foreign_key: :assignee_id,
    inverse_of: :assignee,
    dependent: :restrict_with_error

  enum :role, { member: 0, admin: 1 }, default: :member

  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false },
    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :api_token_digest, presence: true, uniqueness: true

  normalizes :email, with: ->(email) { email.strip.downcase }

  def self.digest_token(token)
    Digest::SHA256.hexdigest(token)
  end

  def self.authenticate_token(token)
    return if token.blank?

    find_by(api_token_digest: digest_token(token))
  end

  def api_token=(token)
    self.api_token_digest = self.class.digest_token(token)
  end
end
