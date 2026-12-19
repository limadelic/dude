require_relative 'agents'
require_relative 'clean'
require_relative 'merge'
require_relative 'minion'
require_relative 'resolver'
require_relative 'restore'
require_relative 'riley'
require_relative 'transcript'

module Dude
  module Local
    class Asks
      NEWLINE = "\n"

      def initialize(input, claude)
        @input = input
        @claude = claude
      end

      def call
        return unless path && File.file?(path)

        restore.call.join(NEWLINE)
      end

      private

      def restore
        own = local
        Restore.new(Riley.new(own), old_asks, clean(own), own)
      end

      def old_asks
        fresh = Merge.new(path).fresh_times
        Transcript.new(path: path).asks.reject do |ask|
          fresh.include?(ask.time)
        end
      end

      def clean(own)
        Clean.new(Clean.cache(path), own, minion)
      end

      def minion
        row = agent_row
        known?(row) ? Minion.new(row['name'], row['cwd']) : Minion.new
      end

      def agent_row
        Agents.new.by_session(@input['session_id'])
      rescue Agents::Error
        nil
      end

      def known?(row)
        row && row['name'] && row['cwd']
      end

      def local
        Resolver.new(@input, @claude).path
      end

      def path
        value = @input['transcript_path']
        value && File.expand_path(value)
      end
    end
  end
end
