require_relative '../env'
require_relative '../files'

module Dude
  module StatusLine
    class Account
      SUBSCRIPTIONS = %w[claude_max claude_pro]
      ENTERPRISE = 'claude_enterprise'

      def initialize(session, files: Files)
        @session = session
        @files = files
      end

      def subscription?
        return true if @session['rate_limits']

        SUBSCRIPTIONS.include?(org_type)
      end

      def enterprise?
        org_type == ENTERPRISE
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
          json = read_json
          json.is_a?(Hash) ? json : {}
        end
      end

      def read_json
        @files.json(File.join(Env.home, '.claude.json'))
      rescue JSON::ParserError, SystemCallError, EncodingError
        nil
      end
    end
  end
end
