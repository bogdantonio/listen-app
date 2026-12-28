class User < ApplicationRecord
  # Also read by the live checklist in the browser, so each pattern must be valid in Ruby and JavaScript.
  PASSWORD_REQUIREMENTS = {
    "at least 8 characters" => /.{8,}/,
    "an uppercase letter" => /\p{Lu}/,
    "a lowercase letter" => /\p{Ll}/,
    "a number" => /\d/
  }.freeze

  has_secure_password
  has_many :sessions, dependent: :destroy

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :username, presence: true, uniqueness: { case_sensitive: false }
  validate :password_meets_requirements, if: -> { password.present? }
  validate :password_differs_from_current, on: :update, if: -> { password.present? }

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  before_validation :generate_default_name, on: :create

  private

  def password_meets_requirements
    missing = PASSWORD_REQUIREMENTS.reject { |_, pattern| password.match?(pattern) }.keys
    errors.add(:password, "needs #{missing.to_sentence}") if missing.any?
  end

  def password_differs_from_current
    if BCrypt::Password.new(password_digest_was).is_password?(password)
      errors.add(:password, "can't be the same as your current one")
    end
  end

  def generate_default_name
    if username.blank?
       self.username = "user_#{Time.current.strftime('%Y%m%d%H%M%S%6N')}"
    end
  end
end
