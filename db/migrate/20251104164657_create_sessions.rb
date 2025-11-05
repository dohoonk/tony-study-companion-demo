class CreateSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :sessions do |t|
      t.references :student, null: false, foreign_key: true
      t.integer :status, default: 0 # 0: scheduled, 1: completed, 2: summarized
      t.datetime :completed_at
      t.string :subject
      t.integer :duration_minutes
      t.text :transcript
      t.datetime :occurred_at

      t.timestamps
    end

    add_index :sessions, :status
    add_index :sessions, :occurred_at
  end
end
