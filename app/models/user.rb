class User < ApplicationRecord
  has_secure_password # Requiere gem 'bcrypt'. Maneja password y password_confirmation

  has_many :projects, dependent: :destroy
  has_many :assigned_tasks, class_name: "Task", foreign_key: "assigned_user_id", dependent: :nullify

  validates :name, presence: true
  validates :email, presence: true, uniqueness: {case_sensitive: false}, format: {with: URI::MailTo::EMAIL_REGEXP }
end
