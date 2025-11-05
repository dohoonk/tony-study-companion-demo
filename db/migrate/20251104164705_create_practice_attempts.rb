class CreatePracticeAttempts < ActiveRecord::Migration[8.0]
  def change
    create_table :practice_attempts do |t|
      t.references :student, null: false, foreign_key: true
      t.references :practice_item, null: false, foreign_key: true
      t.boolean :correct
      t.text :student_answer

      t.timestamps
    end

    # Indexes for query optimization
    add_index :practice_attempts, [:student_id, :practice_item_id] unless index_exists?(:practice_attempts, [:student_id, :practice_item_id])
    add_index :practice_attempts, [:student_id, :created_at] unless index_exists?(:practice_attempts, [:student_id, :created_at])
    add_index :practice_attempts, :created_at unless index_exists?(:practice_attempts, :created_at)
  end
end
