require 'test_helper'
require 'minitest/mock'

class StatsControllerTest < ActionDispatch::IntegrationTest
  test 'should relay the script with the visitor IP from Cloudflare' do
    seen = nil
    fetch = ->(method, path, headers, body) { seen = [method, path, headers, body]; [200, 'application/javascript', '/*umami*/'] }
    StatsController.stub(:fetch, fetch) do
      get '/stats/lumen.js', headers: { 'CF-Connecting-IP' => '203.0.113.7', 'User-Agent' => 'Firefox' }
    end
    assert_response :success
    assert_equal '/*umami*/', response.body
    assert_equal 'max-age=86400, public', response.headers['Cache-Control']
    assert_equal ['GET', 'lumen.js'], seen[0, 2]
    assert_equal '203.0.113.7', seen[2]['X-Art-Client-Ip']
    assert_nil response.headers['Set-Cookie']
  end

  test 'should relay events without CSRF token nor cache' do
    seen = nil
    fetch = ->(method, path, headers, body) { seen = [method, path, body]; [200, 'application/json', '{"ok":true}'] }
    StatsController.stub(:fetch, fetch) do
      post '/stats/api/lumen.json', params: '{"type":"event"}', headers: { 'Content-Type' => 'application/json' }
    end
    assert_response :success
    assert_equal ['POST', 'api/lumen.json', '{"type":"event"}'], seen
    assert_equal 'no-store', response.headers['Cache-Control']
  end

  test 'should answer 502 when Umami is down' do
    StatsController.stub(:fetch, ->(*) { raise Net::OpenTimeout }) { get '/stats/lumen.js' }
    assert_response :bad_gateway
  end
end
