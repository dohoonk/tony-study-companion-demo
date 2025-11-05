class CreateStudents < ActiveRecord::Migration[8.0]
  def change
    create_table :students do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.integer :grade
      t.string :school
      t.jsonb :preferences

      t.timestamps
    end
  end
end
