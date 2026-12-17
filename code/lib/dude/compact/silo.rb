require_relative '../compact'
require_relative 'agents'
require_relative 'clean'
require_relative 'minion'
require_relative 'transcript'
require_relative 'riley'

module Dude
  class Compact
    class Silo
      def initialize(name, local = nil)
        @name = name
        @local = local
      end

      def call
        row = Agents.new(@name).find
        transcript = Transcript.new(row['sessionId'])
        own = local(row)
        cleaner = clean(row, transcript, own)
        Compact.new(
          Riley.new(own), transcript.asks, cleaner, own,
          Compact.block(row['sessionId'], row['cwd'])
        ).call
      end

      private

      def clean(row, transcript, own)
        minion = Minion.new(@name, row['cwd'])
        Clean.new(Clean.cache(transcript.find), own, minion)
      end

      def local(row)
        @local || Compact.local(row['sessionId'], row['cwd'])
      end
    end
  end
end
