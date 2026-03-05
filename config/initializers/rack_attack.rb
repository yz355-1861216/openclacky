class Rack::Attack
  # Store in PostgreSQL via ActiveRecord cache
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

  # Anonymous read requests: 100 req/min per IP
  throttle('hub/anon/read', limit: 100, period: 1.minute) do |req|
    if req.path.start_with?('/skills') && req.get? && !req.env['warden']&.user
      req.ip
    end
  end

  # Authenticated read requests: 300 req/min per user
  throttle('hub/auth/read', limit: 300, period: 1.minute) do |req|
    if req.path.start_with?('/skills') && req.get? && req.env['warden']&.user
      req.env['warden'].user.id
    end
  end

  # Write/publish requests: 30 req/min per user
  throttle('hub/write', limit: 30, period: 1.minute) do |req|
    if req.path.start_with?('/my/skills') && (req.post? || req.put? || req.patch? || req.delete?) && req.env['warden']&.user
      req.env['warden'].user.id
    end
  end

  # Download requests (anonymous): 50 req/min per IP
  throttle('hub/download/anon', limit: 50, period: 1.minute) do |req|
    if req.path.include?('/download') && req.post? && !req.env['warden']&.user
      req.ip
    end
  end

  # Download requests (authenticated): 100 req/min per user
  throttle('hub/download/auth', limit: 100, period: 1.minute) do |req|
    if req.path.include?('/download') && req.post? && req.env['warden']&.user
      req.env['warden'].user.id
    end
  end

  # Custom response for throttled requests
  self.throttled_responder = lambda do |env|
    retry_after = env['rack.attack.match_data'][:period]
    [
      429,
      {
        'Content-Type' => 'application/json',
        'Retry-After' => retry_after.to_s
      },
      [{ error: 'Rate limit exceeded. Please try again later.' }.to_json]
    ]
  end
end
