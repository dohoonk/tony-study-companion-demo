class Rack::Attack
  # Configure Redis or use in-memory store for development
  # For production, use Redis: Rack::Attack.cache.store = ActiveSupport::Cache::RedisStore.new
  
  # Throttle all requests by IP (60 requests per 15 minutes)
  throttle("req/ip", limit: 60, period: 15.minutes) do |req|
    req.ip
  end

  # Throttle chat API by user (60 requests per 15 minutes)
  throttle("api/companion/chat", limit: 60, period: 15.minutes) do |req|
    if req.path == "/api/companion/chat" && req.session && req.session[:user_id]
      "chat:#{req.session[:user_id]}"
    end
  end

  # Throttle practice submissions by user (100 requests per 15 minutes)
  throttle("api/practice", limit: 100, period: 15.minutes) do |req|
    if req.path.start_with?("/api/practice") && req.session && req.session[:user_id]
      "practice:#{req.session[:user_id]}"
    end
  end

  # Block suspicious requests
  blocklist("block bad actors") do |req|
    # Block if more than 5 requests per second from same IP
    Rack::Attack::Allow2Ban.filter(req.ip, maxretry: 5, findtime: 10.seconds, bantime: 5.minutes) do
      req.path.start_with?("/api/")
    end
  end

  # Log blocked requests
  ActiveSupport::Notifications.subscribe("rack.attack") do |name, start, finish, request_id, payload|
    req = payload[:request]
    if [:throttle, :blocklist].include?(req.env["rack.attack.match_type"])
      Rails.logger.warn "[Rack::Attack] #{req.env['rack.attack.match_type']} #{req.ip} #{req.path}"
    end
  end
end

