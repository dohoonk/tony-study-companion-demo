class CompanionMemory < ApplicationRecord
  belongs_to :session
  has_one :embedding

  # Store skills_covered and misconceptions as JSON arrays
  attribute :skills_covered, :json, default: []
  attribute :misconceptions, :json, default: []
end
