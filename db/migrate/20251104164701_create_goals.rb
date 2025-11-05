class CreateGoals < ActiveRecord::Migration[8.0]
  def change
    create_table :goals do |t|
      t.references :student, null: false, foreign_key: true
      t.string :name
      t.integer :progress_pct, default: 0

      t.timestamps
    end

    # Index already created by t.references
    # add_index :goals, :student_id unless index_exists?(:goals, :student_id)
  end
end
