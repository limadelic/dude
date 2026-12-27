require_relative '../helpers/json'

module Dude
  module StatusLine
    class Account
      include Dude::Helpers::Json

      SUBSCRIPTIONS = %w[claude_max claude_pro]

      def initialize(session, reader: self)
        @session = session
        @reader = reader
      end

      def subscription?
        return true if @session['rate_limits']

        SUBSCRIPTIONS.include?(org_type)
      end

      def email
        config.dig('oauthAccount', 'emailAddress')
      end

      private

      def org_type
        config.dig('oauthAccount', 'organizationType')
      end

      def config
        @config ||= begin
          json = @reader.read_json(File.expand_path('~/.claude.json'))
          json.is_a?(Hash) ? json : {}
        end
      end
    end
  end
end
