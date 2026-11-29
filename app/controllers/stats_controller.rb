require 'net/http'

# Umami (stats.camilleroux.com) served from the site itself, like art.camilleroux.com does,
# so ad blockers' lists of analytics hosts don't drop it: only its script and its endpoint.
class StatsController < ActionController::Base
  UPSTREAM = URI('https://stats.camilleroux.com')
  SCRIPT = 'lumen.js'

  # A public script and a public event endpoint, no session: the CSRF checks (including the one against
  # cross-origin GET of JavaScript) don't apply
  skip_forgery_protection

  # GET /stats/lumen.js and POST /stats/api/lumen.json
  def relay
    path = request.post? ? 'api/lumen.json' : SCRIPT
    headers = {
      'User-Agent' => request.user_agent.to_s,
      # Umami reads the visitor's address from this header (CLIENT_IP_HEADER): only to find
      # the country and tell visitors apart, never stored. Cloudflare gives the real one.
      'X-Art-Client-Ip' => request.headers['CF-Connecting-IP'].presence || request.remote_ip,
      'Content-Type' => request.content_type,
      'Accept-Language' => request.headers['Accept-Language']
    }.compact
    status, type, body = self.class.fetch(request.method, path, headers, (request.raw_post if request.post?))
    path == SCRIPT ? expires_in(1.day, public: true) : response.headers['Cache-Control'] = 'no-store'
    request.session_options[:skip] = true
    render body: body, status: status, content_type: type || 'text/plain'
  rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, SystemCallError, OpenSSL::SSL::SSLError
    head :bad_gateway
  end

  # [status, content type, body] of the upstream response
  def self.fetch(method, path, headers, body)
    Net::HTTP.start(UPSTREAM.host, UPSTREAM.port, use_ssl: true, open_timeout: 3, read_timeout: 5) do |http|
      res = http.send_request(method, "/#{path}", body, headers)
      [res.code.to_i, res['Content-Type'], res.body]
    end
  end
end
