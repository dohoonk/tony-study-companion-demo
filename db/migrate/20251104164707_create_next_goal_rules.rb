class CreateNextGoalRules < ActiveRecord::Migration[8.0]
  def change
    create_table :next_goal_rules do |t|
      t.references :from_goal, null: false, foreign_key: { to_table: :goals }
      t.references :to_goal, null: false, foreign_key: { to_table: :goals }
      t.integer :priority

      t.timestamps
    end

    # Indexes already created by t.references
    # add_index :next_goal_rules, :from_goal_id unless index_exists?(:next_goal_rules, :from_goal_id)
    add_index :next_goal_rules, [:from_goal_id, :priority] unless index_exists?(:next_goal_rules, [:from_goal_id, :priority])
  end
end
