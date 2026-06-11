class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.string :title, null: false
      t.text :description
      t.integer :status, null: false, default: 0
      t.date :due_date
      t.references :project, null: false, index: false, foreign_key: true
      t.references :assignee, index: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
