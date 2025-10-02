class ScoreEvent < ApplicationRecord
  belongs_to :user
  belongs_to :neighborhood

  # Validations
  validates :points, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :source, presence: true
  validates :occurred_at, presence: true

  # Scopes
  scope :for_week, ->(week_start, week_end) { where(occurred_at: week_start..week_end) }
  scope :recent, -> { order(occurred_at: :desc) }
end
