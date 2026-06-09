class Project < ApplicationRecord
  belongs_to :user  # El dueño del proyecto
  has_many :tasks, dependent: :destroy

  validates :name, presence: true, length: { maximum: 100 }
  validates :description, length: { maximum: 500 }, allow_blank: true
end
