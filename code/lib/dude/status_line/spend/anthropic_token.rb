require 'json'
require_relative '../../launch/child'

module Dude
  module StatusLine
    module Spend
      class AnthropicToken
        def self.fetch = new.fetch

        def initialize(
          path: File.expand_path('~/.claude/.credentials.json'),
          file: File,
          shell: Dude::Launch::Child
        )
          @path = path
          @file = file
          @shell = shell
        end

        def fetch
          file_token || key_token
        end

        private

        def file_token
          return nil unless @file.exist?(@path)

          token_in(JSON.parse(@file.read(@path)))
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
