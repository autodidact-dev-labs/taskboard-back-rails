class Task < ApplicationRecord
  belongs_to :project
  belongs_to :assigned_user, class_name: "User", foreign_key: "assigned_user_id", optional: true

  # Enum guarda un entero en la BD pero expone strings legibles
  enum :status, {
    pending:     0,
    in_progress: 1,
    completed:   2
  }

  validates :title,  presence: true, length: { maximum: 150 }
  validates :status, presence: true
end
