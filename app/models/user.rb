class User < ApplicationRecord
  devise :database_authenticatable, :validatable

  has_many :brand_memberships, dependent: :restrict_with_error
  has_many :brands, through: :brand_memberships

  validates :name, presence: true
  before_update :revoke_sessions, if: -> { will_save_change_to_active?(to: false) }

  def active_for_authentication?
    super && active?
  end

  def authenticatable_salt
    "#{super}:#{session_version}"
  end

  private

  def revoke_sessions
    self.session_version += 1
  end
end
