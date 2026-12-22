require_relative '../helpers/json'

module Dude
  module StatusLine
    class Account
      include Dude::Helpers::Json

      SUBSCRIPTIONS = %w[claude_max claude_pro]

      def initialize(session)
        @session = session
      end

      def subscription?
        return true if @session['rate_limits']

        SUBSCRIPTIONS.include?(organization_type)
      end

      def email
        config.dig('oauthAccount', 'emailAddress')
      end

      private

      def organization_type
        config.dig('oauthAccount', 'organizationType')
      end

      def config
        @config ||= begin
          json = read_json(File.expand_path('~/.claude.json'))
          json.is_a?(Hash) ? json : {}
        end
      end
    end
  end
end
