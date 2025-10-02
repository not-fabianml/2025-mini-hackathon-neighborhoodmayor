class MayorTitle < ApplicationRecord
  belongs_to :neighborhood
  belongs_to :user

  # Validations
  validates :week_start, presence: true
  validates :week_end, presence: true
  validates :score, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :neighborhood_id, uniqueness: { scope: [:week_start, :week_end] }

  # Scopes
  scope :current, -> { where("week_start <= ? AND week_end >= ?", Date.today, Date.today) }
end
