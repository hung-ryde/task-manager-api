class AddIndexes < ActiveRecord::Migration[8.1]
  def change
    add_index :users, :email, unique: true
    add_index :users, :api_token_digest, unique: true
    add_index :projects, :owner_id
    add_index :tasks, :project_id
    add_index :tasks, :assignee_id
    add_index :tasks, :status
    add_index :tasks, %i[project_id assignee_id]
  end
end
