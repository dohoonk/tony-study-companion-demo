class NextGoalRule < ApplicationRecord
  belongs_to :from_goal, class_name: "Goal"
  belongs_to :to_goal, class_name: "Goal"

  validates :priority, presence: true

  scope :ordered, -> { order(:priority) }
end
