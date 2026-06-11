class Task < ApplicationRecord
  belongs_to :project
  belongs_to :assignee, class_name: "User", inverse_of: :assigned_tasks, optional: true

  enum :status, { todo: 0, in_progress: 1, done: 2 }, default: :todo

  validates :title, presence: true, length: { maximum: 160 }
end
