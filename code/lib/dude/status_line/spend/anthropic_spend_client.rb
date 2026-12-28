require 'json'
require 'uri'
require_relative 'http'

module Dude
  module StatusLine
    module Spend
      def self.client = AnthropicSpendClient

      class AnthropicSpendClient
        API_URL = 'https://api.anthropic.com/api/oauth/usage'

        def initialize(token, http = Http.new)
          @token = token
          @http = http
        end

        def fetch
          usage(JSON.parse(@http.get(uri, headers)))
        rescue StandardError
          nil
        end

        private

        def uri = @uri ||= URI(API_URL)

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
