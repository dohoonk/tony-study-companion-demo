# Circuit breaker pattern for OpenAI API calls
class CircuitBreakerService
  OPEN_STATE = "open"
  CLOSED_STATE = "closed"
  HALF_OPEN_STATE = "half_open"

  FAILURE_THRESHOLD = 5
  TIMEOUT_DURATION = 5.minutes

  class << self
    def check_state
      state = Rails.cache.read("llm_circuit_state") || CLOSED_STATE
      opened_at = Rails.cache.read("llm_circuit_opened_at")

      case state
      when OPEN_STATE
        if opened_at && Time.current > opened_at + TIMEOUT_DURATION
          # Transition to half-open
          Rails.cache.write("llm_circuit_state", HALF_OPEN_STATE)
          HALF_OPEN_STATE
        else
          OPEN_STATE
        end
      when HALF_OPEN_STATE, CLOSED_STATE
        state
      else
        CLOSED_STATE
      end
    end

    def record_success
      Rails.cache.delete("llm_circuit_failure_count")
      Rails.cache.write("llm_circuit_state", CLOSED_STATE)
    end

    def record_failure
      count = (Rails.cache.read("llm_circuit_failure_count") || 0) + 1
      Rails.cache.write("llm_circuit_failure_count", count)

      if count >= FAILURE_THRESHOLD
        Rails.cache.write("llm_circuit_state", OPEN_STATE)
        Rails.cache.write("llm_circuit_opened_at", Time.current)
        Rails.logger.warn("[CircuitBreaker] Circuit opened after #{count} failures")
      end
    end

    def available?
      state = check_state
      state != OPEN_STATE
    end

    def safe_mode?
      check_state == OPEN_STATE
    end
  end
end

