# Base service for OpenAI API interactions
class OpenAIService
  BASE_URL = "https://api.openai.com/v1"

  def initialize
    @api_key = ENV.fetch("OPENAI_API_KEY") { nil }
    @api_key = @api_key&.strip
    if @api_key.nil? || @api_key.empty?
      Rails.logger.warn("OPENAI_API_KEY not set. AI features will be unavailable.")
      @api_key = nil
    end
    @client = Faraday.new(url: BASE_URL) do |conn|
      conn.request :json
      conn.response :json
      conn.adapter Faraday.default_adapter
    end
  end

  protected

  def make_request(endpoint, payload, retries: 3)
    # Check if API key is available
    if @api_key.nil? || @api_key.empty?
      raise "OpenAI API key not configured. Please set OPENAI_API_KEY environment variable in your .env file."
    end

    # Check circuit breaker
    unless CircuitBreakerService.available?
      Rails.logger.warn("[OpenAI] Circuit breaker is open, request blocked")
      raise "OpenAI service is temporarily unavailable"
    end

    attempts = 0
    begin
      response = @client.post("#{BASE_URL}#{endpoint}") do |req|
        req.headers["Authorization"] = "Bearer #{@api_key}"
        req.body = payload
        req.options.timeout = 30 # 30 second timeout
      end

      if response.success?
        CircuitBreakerService.record_success
        response.body
      else
        CircuitBreakerService.record_failure
        raise "OpenAI API error: #{response.status} - #{response.body}"
      end
    rescue => e
      attempts += 1
      if attempts < retries
        sleep(2 ** attempts) # Exponential backoff
        retry
      else
        CircuitBreakerService.record_failure
        Rails.logger.error("OpenAI API request failed after #{retries} attempts: #{e.message}")
        raise
      end
    end
  end
end

