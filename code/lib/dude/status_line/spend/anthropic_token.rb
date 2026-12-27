require 'json'
require_relative '../../launch/child'

module Dude
  module StatusLine
    module Spend
      class AnthropicToken
        def self.fetch
          file_token || key_token
        end

        private

        def self.file_token
          creds_path = File.expand_path('~/.claude/.credentials.json')
          return nil unless File.exist?(creds_path)

          token_in(JSON.parse(File.read(creds_path)))
        rescue StandardError
          nil
        end

        def self.key_token
          out, _, status = keychain
          return '' unless status.success?

          token_in(JSON.parse(out)) || ''
        rescue StandardError
          ''
        end

        def self.keychain
          Dude::Launch::Child.capture3(
            'security', 'find-generic-password',
            '-s', 'Claude Code-credentials',
            '-w'
          )
        end

        def self.token_in(creds)
          creds.dig('claudeAiOauth', 'accessToken')
        end
      end
    end
  end
end
