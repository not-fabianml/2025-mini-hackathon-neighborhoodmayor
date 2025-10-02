class Badge < ApplicationRecord
  # Associations
  has_many :user_badges, dependent: :destroy
  has_many :users, through: :user_badges

  # Validations
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true
  validates :description, presence: true
end
