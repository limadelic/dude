require 'json'
require_relative '../compact'
require_relative 'agents'
require_relative 'clean'
require_relative 'minion'
require_relative 'local'
require_relative 'transcript'
require_relative 'riley'

module Dude
  class Compact
    class Session
      NONE = 'compact error: no transcript'

      def initialize(input, local = nil)
        @input = input
        @local = local
      end

      def call
        asks = transcript.asks
        row = Agents.new.by_session(hook['session_id'])
        Compact.new(riley(row), asks, clean(row)).call
      end

      private

      def clean(row)
        Clean.new(Clean.cache(path), local(row), minion(row))
      end

      def minion(row)
        known?(row) ? Minion.new(row['name'], row['cwd']) : Minion.new
      end

      def local(row)
        return @local if @local

        Local.new(row['name'], row['cwd']).path if known?(row)
      end

      def riley(row)
        return unless known?(row)

        Riley.new(row['name'], row['cwd']).line
      end

      def known?(row)
        row && row['name'] && row['cwd']
      end

      def transcript
        raise Transcript::Error, NONE unless path && File.file?(path)

        Transcript.new(path: path)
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
