class Neighborhood < ApplicationRecord
  # Associations
  has_many :score_events, dependent: :destroy
  has_many :mayor_titles, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :emoji, presence: true

  # Scopes
  scope :active, -> { where(is_active: true) }

  # Get current mayor for this neighborhood
  def current_mayor(week_start = Date.today.beginning_of_week(:monday), week_end = week_start + 13.days)
    mayor_titles.find_by(week_start: week_start, week_end: week_end)
  end

  # Get leaderboard for current week
  def leaderboard(week_start = Date.today.beginning_of_week(:monday), week_end = week_start + 13.days)
    User.joins(:score_events)
        .where(score_events: { neighborhood_id: id, occurred_at: week_start..week_end })
        .group("users.id")
        .select("users.*, SUM(score_events.points) as total_points")
        .order("total_points DESC")
  end

  # Calculate total points for this neighborhood in current week
  def weekly_total(week_start = Date.today.beginning_of_week(:monday), week_end = week_start + 13.days)
    score_events.where(occurred_at: week_start..week_end).sum(:points)
  end
end
