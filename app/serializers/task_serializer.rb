class TaskSerializer
  include JSONAPI::Serializer

  attributes :id, :title, :description, :status, :due_date, :created_at, :project_id

  attribute :assigned_to do |task|
    task.assigned_user&.name  # &. = nil-safe: si no hay usuario asignado devuelve nil
  end
end
