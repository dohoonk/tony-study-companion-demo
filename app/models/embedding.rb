class Embedding < ApplicationRecord
  belongs_to :companion_memory

  # Use neighbor gem for vector operations
  has_neighbors :embedding
end
