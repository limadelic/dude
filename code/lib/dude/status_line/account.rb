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

      private

      def organization_type
        config = read_json(File.expand_path('~/.claude.json'))
        config.dig('oauthAccount', 'organizationType') if config.is_a?(Hash)
      end
    end
  end
end
