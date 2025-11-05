class CreateEmbeddings < ActiveRecord::Migration[8.0]
  def change
    # Check if pgvector extension is available
    unless extension_enabled?("vector")
      raise <<~ERROR
        pgvector extension is required but not available.
        
        To install on macOS with Postgres.app:
        1. Run: brew install pgvector
        2. Run: bash install_pgvector.sh
        3. Restart Postgres.app
        4. Run migrations again
        
        Or see INSTALL_PGVECTOR.md for detailed instructions.
      ERROR
    end

    create_table :embeddings do |t|
      t.references :companion_memory, null: false, foreign_key: true
      t.vector :embedding, limit: 1536 # text-embedding-3-small dimension

      t.timestamps
    end

    # Create ivfflat index for vector similarity search
    # Note: Index creation may need to be done after data is loaded
    # Using neighbor gem's built-in indexing
  end
end
