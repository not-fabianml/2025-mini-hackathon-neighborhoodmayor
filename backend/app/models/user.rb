class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :jwt_authenticatable, jwt_revocation_strategy: JwtDenylist

  # Associations
  has_many :score_events, dependent: :destroy
  has_many :mayor_titles, dependent: :destroy
  has_many :user_badges, dependent: :destroy
  has_many :badges, through: :user_badges

  # Validations
  validates :display_name, presence: true
  validates :role, presence: true, inclusion: { in: %w[user admin] }

  # Calculate total points for current week
  def weekly_score(week_start = Date.today.beginning_of_week(:monday), week_end = week_start + 13.days)
    score_events
      .where(occurred_at: week_start..week_end)
      .sum(:points)
  end

  # Get score for a specific neighborhood
  def neighborhood_score(neighborhood_id, week_start = Date.today.beginning_of_week(:monday), week_end = week_start + 13.days)
    score_events
      .where(neighborhood_id: neighborhood_id, occurred_at: week_start..week_end)
      .sum(:points)
  end

  def admin?
    role == "admin"
  end
end
