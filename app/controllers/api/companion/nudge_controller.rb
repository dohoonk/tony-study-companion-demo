class Api::Companion::NudgeController < Api::BaseController
  def show
    student = current_student
    
    should_show = student.should_show_retention_nudge?
    
    if should_show
      first_session = student.sessions.order(:occurred_at).first
      days_since = first_session ? ((Time.current - first_session.occurred_at) / 1.day).round : 0
      sessions_count = student.completed_sessions_count
      
      message = if days_since >= 7
        "You've completed #{sessions_count} session#{sessions_count != 1 ? 's' : ''} in your first week. Book your next session to keep building on your progress!"
      else
        "You're #{days_since} day#{days_since != 1 ? 's' : ''} into your learning journey. Book your next session to maintain momentum!"
      end
      
      render json: {
        should_show: true,
        message: message,
        days_since_first_session: days_since,
        sessions_count: sessions_count
      }
    else
      render json: { should_show: false }
    end
  end
end

