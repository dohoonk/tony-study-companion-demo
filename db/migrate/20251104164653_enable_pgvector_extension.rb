class EnablePgvectorExtension < ActiveRecord::Migration[8.0]
  def change
    # Only enable if extension is available
    # For local development, install pgvector first: brew install pgvector
    # Or use: CREATE EXTENSION IF NOT EXISTS vector;
    if extension_available?("vector")
      enable_extension "vector" unless extension_enabled?("vector")
    else
      puts "WARNING: pgvector extension not available. Install with: brew install pgvector"
      puts "Continuing migration without vector extension..."
    end
  end

  private

  def extension_available?(name)
    connection.execute("SELECT 1 FROM pg_available_extensions WHERE name = '#{name}'").any?
  rescue
    false
  end
end
