class ProjectSerializer < ActiveModel::Serializer
  attributes :id, :name, :description, :created_at, :updated_at
  belongs_to :owner, serializer: UserSerializer
end
