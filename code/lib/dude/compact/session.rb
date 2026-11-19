require 'json'
require_relative '../compact'
require_relative 'agents'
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
        asks = transcript.turns.select(&:ask?)
        Compact.new(riley, asks).call
      end

      private

      def transcript
        raise Transcript::Error, NONE unless path && File.file?(path)

        Transcript.new(path: path)
      end

      def riley
        row = Agents.new.by_session(hook['session_id'])
        return unless row && row['name']

        Riley.new(row['name'], row['cwd']).line
      end

      def path
        hook['transcript_path']
      end

      def hook
        JSON.parse(@input)
      rescue JSON::ParserError
        {}
      end
    end
  end
end
