require 'json'
require_relative '../compact'
require_relative 'agents'
require_relative 'clean'
require_relative 'transcript'
require_relative 'riley'

module Dude
  class Compact
    class Session
      NONE = 'compact error: no transcript'

      def initialize(input)
        @input = input
      end

      def call
        asks = transcript.asks
        Compact.new(riley, asks, clean).call
      end

      private

      def clean
        Clean.new(Clean.cache(path))
      end

      def transcript
        raise Transcript::Error, NONE unless path && File.file?(path)

        Transcript.new(path: path)
      end

      def riley
        row = Agents.new.by_session(hook['session_id'])
        return unless row && row['name'] && row['cwd']

        Riley.new(row['name'], row['cwd']).line
      end

      def path
        value = hook['transcript_path']
        value && File.expand_path(value)
      end

      def hook
        parsed = JSON.parse(@input)
        parsed.is_a?(Hash) ? parsed : {}
      rescue JSON::ParserError
        {}
      end
    end
  end
end
