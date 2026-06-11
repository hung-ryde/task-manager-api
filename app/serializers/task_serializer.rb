class TaskSerializer < ActiveModel::Serializer
  attributes :id, :title, :description, :status, :due_date, :project_id, :created_at, :updated_at
  belongs_to :assignee, serializer: UserSerializer
end
