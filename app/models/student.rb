class Student < ApplicationRecord
  belongs_to :user
  has_many :sessions
  has_many :goals
  has_many :practice_attempts
  has_many :companion_memories, through: :sessions

  def first_session_date
    sessions.order(:occurred_at).first&.occurred_at
  end

  def completed_sessions_count
    sessions.where(status: :completed).count
  end

  def should_show_retention_nudge?
    return false unless first_session_date

    day_7 = first_session_date + 7.days
    return false if Time.current < day_7

    completed_sessions_count < 3
  end

  # Testing helper: Quickly set up retention nudge scenario
  def setup_retention_nudge_test!(days_ago: 8, sessions_count: 2)
    first_session = sessions.order(:occurred_at).first
    
    if first_session
      first_session.update!(occurred_at: days_ago.days.ago, status: :completed, completed_at: days_ago.days.ago)
    else
      Session.create!(
        student: self,
        subject: "Test Subject",
        duration_minutes: 60,
        transcript: "Test transcript",
        occurred_at: days_ago.days.ago,
        status: :completed,
        completed_at: days_ago.days.ago
      )
    end
    
    # Create additional sessions to reach desired count
    current_count = completed_sessions_count
    (sessions_count - current_count).times do |i|
      Session.create!(
        student: self,
        subject: "Test Subject",
        duration_minutes: 60,
        transcript: "Test transcript",
        occurred_at: (days_ago - i - 1).days.ago,
        status: :completed,
        completed_at: (days_ago - i - 1).days.ago
      )
    end
    
    self
  end
end
