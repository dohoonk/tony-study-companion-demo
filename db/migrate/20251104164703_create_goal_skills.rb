class CreateGoalSkills < ActiveRecord::Migration[8.0]
  def change
    create_table :goal_skills do |t|
      t.references :goal, null: false, foreign_key: true
      t.references :skill, null: false, foreign_key: true

      t.timestamps
    end
  end
end
