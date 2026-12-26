require 'net/http'
require 'json'
require 'uri'

module Dude
  module StatusLine
    module Spend
      class AnthropicSpendClient
        API_URL = 'https://api.anthropic.com/api/oauth/usage'
        LOOPBACK = %w[127.0.0.1 localhost ::1].freeze

        def initialize(token, http_factory = nil, api_url = nil)
          @token = token
          @http_factory = http_factory || method(:default_http_factory)
          @api_url = api_url
        end

        def fetch
          uri = URI(api_url)
          return nil unless secure?(uri)

          parse_response(request_to(uri))
        rescue StandardError
          nil
        end

        private

        def api_url
          @api_url || API_URL
        end

        def request_to(uri)
          @http_factory.call(uri).request(build_request(uri))
        end

        def secure?(uri)
          return true if uri.scheme == 'https'

          uri.scheme == 'http' && LOOPBACK.include?(uri.hostname)
        end

        def build_request(uri)
          req = Net::HTTP::Get.new(uri.path)
          set_headers(req)
          req
        end

        def set_headers(req)
          req['Authorization'] = "Bearer #{@token}"
          req['anthropic-version'] = '2023-06-01'
          req['Content-Type'] = 'application/json'
          req['User-Agent'] = 'claude-code/latest'
        end

        def default_http_factory(uri)
          http = Net::HTTP.new(uri.hostname, uri.port)
          http.use_ssl = uri.scheme == 'https'
          http
        end

        def parse_response(response)
          return nil unless response.is_a?(Net::HTTPSuccess)

          data = JSON.parse(response.body)
          spend = spend_from(data)
          { spend: spend, limit: limit_from(data) } if spend
        end

        def spend_from(data)
          spend_from_activity_server(data) || spend_from_real_api(data)
        end

        def limit_from(data)
          limit = data.dig('extra_usage', 'monthly_limit')
          limit / 100.0 if limit.is_a?(Numeric)
        end

        def spend_from_activity_server(data)
          results = data.dig('results', 0, 'metrics', 'spend')
          results if results
        end

        def spend_from_real_api(data)
          used_credits = data.dig('extra_usage', 'used_credits')
          used_credits / 100.0 if used_credits.is_a?(Numeric)
        end
      end
    end
  end
end
