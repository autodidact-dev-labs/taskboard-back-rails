class ProjectSerializer
  include JSONAPI::Serializer

  attributes :id, :name, :description, :created_at

  # Cuenta las tareas sin hacer una query extra (usa counter cache si la BD crece)
  attribute :tasks_count do |project|
    project.tasks.count
  end

  attribute :owner_name do |project|
    project.user.name
  end
end
