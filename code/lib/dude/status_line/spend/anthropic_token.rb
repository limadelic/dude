require 'json'
require_relative '../../env'
require_relative '../../files'
require_relative '../../shell'

module Dude
  module StatusLine
    module Spend
      class AnthropicToken
        def self.fetch = new.fetch

        def initialize(
          path: File.join(Env.claude, '.credentials.json'),
          shell: Dude::Shell
        )
          @path = path
          @shell = shell
        end

        def fetch
          file_token || key_token
        end

        private

        def file_token
          token_in(JSON.parse(Files.read(@path)))
        rescue StandardError
          nil
        end

        def key_token
          out, _, status = keychain
          return '' unless status.success?

          token_in(JSON.parse(out)) || ''
        rescue StandardError
          ''
        end

        def keychain
          @shell.capture3(
            'security', 'find-generic-password',
            '-s', 'Claude Code-credentials',
            '-w'
          )
        end

        def token_in(creds)
          creds.dig('claudeAiOauth', 'accessToken')
        end
      end
    end
  end
end
