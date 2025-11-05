class Session < ApplicationRecord
  belongs_to :student
  has_one :companion_memory

  enum :status, {
    scheduled: 0,
    completed: 1,
    summarized: 2
  }

  validates :transcript, presence: true, if: :completed?
  validates :occurred_at, presence: true
end
