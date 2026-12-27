require 'json'
require 'uri'
require_relative 'http'

module Dude
  module StatusLine
    module Spend
      class AnthropicSpendClient
        API_URL = 'https://api.anthropic.com/api/oauth/usage'
        LOOPBACK = %w[127.0.0.1 localhost ::1].freeze

        def initialize(token, api_url = nil, http = Http.new)
          @token = token
          @api_url = api_url || API_URL
          @http = http
        end

        def fetch
          usage(JSON.parse(@http.get(uri, headers))) if secure?
        rescue StandardError
          nil
        end

        private

        def uri = @uri ||= URI(@api_url)

        def secure?
          return true if uri.scheme == 'https'

          uri.scheme == 'http' && LOOPBACK.include?(uri.hostname)
        end

        def headers
          {
            'Authorization' => "Bearer #{@token}",
            'anthropic-version' => '2023-06-01',
            'Content-Type' => 'application/json',
            'User-Agent' => 'claude-code/latest'
          }
        end

        def usage(data)
          spend = metrics(data) || dollars(data, 'used_credits')
          { spend: spend, limit: dollars(data, 'monthly_limit') } if spend
        end

        def metrics(data) = data.dig('results', 0, 'metrics', 'spend')

        def dollars(data, key)
          cents = data.dig('extra_usage', key)
          cents / 100.0 if cents.is_a?(Numeric)
        end
      end
    end
  end
end
