# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
demo_users = [
  {
    name: "Admin User",
    email: "admin@example.com",
    role: :admin,
    token: "demo-admin-token"
  },
  {
    name: "Project Owner",
    email: "owner@example.com",
    role: :member,
    token: "demo-owner-token"
  },
  {
    name: "Task Assignee",
    email: "assignee@example.com",
    role: :member,
    token: "demo-assignee-token"
  },
  {
    name: "Unrelated User",
    email: "unrelated@example.com",
    role: :member,
    token: "demo-unrelated-token"
  }
]

users = demo_users.to_h do |attributes|
  token = attributes.delete(:token)
  user = User.find_or_initialize_by(email: attributes[:email])
  user.assign_attributes(attributes)
  user.api_token = token
  user.save!
  [ attributes[:email], user ]
end

project = Project.find_or_create_by!(name: "Interview Demo", owner: users["owner@example.com"]) do |record|
  record.description = "A seeded project for exercising authorization."
end

Task.find_or_create_by!(title: "Build the API", project: project) do |task|
  task.description = "Implement Grape endpoints, policies, services, and serializers."
  task.status = :in_progress
  task.due_date = 1.week.from_now.to_date
  task.assignee = users["assignee@example.com"]
end
