class Project < ApplicationRecord
  belongs_to :owner, class_name: "User", inverse_of: :owned_projects
  has_many :tasks, dependent: :destroy

  validates :name, presence: true, length: { maximum: 120 }
end
