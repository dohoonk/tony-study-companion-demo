class CreateCompanionMemories < ActiveRecord::Migration[8.0]
  def change
    create_table :companion_memories do |t|
      t.references :session, null: false, foreign_key: true
      t.string :topic
      t.text :skills_covered # Will store as JSON array
      t.text :misconceptions # Will store as JSON array
      t.text :context_text

      t.timestamps
    end

    # Index is already created by t.references, but add it explicitly if it doesn't exist
    add_index :companion_memories, :session_id unless index_exists?(:companion_memories, :session_id)
  end
end
