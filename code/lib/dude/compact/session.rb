require 'json'
require_relative '../compact'
require_relative 'agents'
require_relative 'clean'
require_relative 'minion'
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
        own = local(row)
        Compact.new(Riley.new(own), asks, clean(row, own), own, block(row)).call
      end

      private

      def clean(row, own)
        Clean.new(Clean.cache(path), own, minion(row))
      end

      def minion(row)
        known?(row) ? Minion.new(row['name'], row['cwd']) : Minion.new
      end

      def block(row)
        Compact.block(hook['session_id'], row['cwd']) if known?(row)
      end

      def local(row)
        return @local if @local

        Compact.local(hook['session_id'], row['cwd']) if known?(row)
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
