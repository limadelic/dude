require_relative 'agents'
require_relative 'block'
require_relative 'clean'
require_relative 'minion'
require_relative 'resolver'
require_relative 'restore'
require_relative 'riley'
require_relative 'transcript'
require_relative 'warnings'

module Dude
  module Local
    class Asks
      NEWLINE = "\n"

      def initialize(input, claude)
        @input = input
        @claude = claude
      end

      def call
        return block unless path && File.file?(path)

        restore.call.join(NEWLINE)
      end

      private

      def restore
        own = local
        asks = Transcript.new(path: path).asks
        Restore.new(Riley.new(own), asks, clean(own), own, block)
      end

      def block
        [
          Block.new(@input, @claude).call,
          *Warnings.new(@input, @claude).call
        ].compact.join(NEWLINE)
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
