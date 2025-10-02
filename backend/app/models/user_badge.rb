class UserBadge < ApplicationRecord
  belongs_to :user
  belongs_to :badge

  # Validations
  validates :user_id, uniqueness: { scope: :badge_id }
  validates :awarded_at, presence: true

  # Callbacks
  before_validation :set_awarded_at, on: :create

  private

  def set_awarded_at
    self.awarded_at ||= Time.current
  end
end
