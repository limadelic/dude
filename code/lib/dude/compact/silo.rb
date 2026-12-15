require_relative '../compact'
require_relative 'agents'
require_relative 'clean'
require_relative 'minion'
require_relative 'local'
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
        riley = Riley.new(@name, row['cwd']).line
        Compact.new(riley, transcript.asks, clean(row, transcript)).call
      end

      private

      def clean(row, transcript)
        minion = Minion.new(@name, row['cwd'])
        Clean.new(Clean.cache(transcript.find), local(row), minion)
      end

      def local(row)
        @local || Local.new(@name, row['cwd']).path
      end
    end
  end
end
