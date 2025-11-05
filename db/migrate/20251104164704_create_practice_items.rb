class CreatePracticeItems < ActiveRecord::Migration[8.0]
  def change
    create_table :practice_items do |t|
      t.references :skill, null: false, foreign_key: true
      t.integer :difficulty, default: 0 # 0: easy, 1: medium, 2: stretch
      t.text :prompt
      t.text :answer
      t.text :hint
      t.text :explanation

      t.timestamps
    end

    add_index :practice_items, [:skill_id, :difficulty]
  end
end
