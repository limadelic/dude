require_relative '../compact'
require_relative 'agents'
require_relative 'clean'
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
        clean = Clean.new(Clean.cache(transcript.find), local(row))
        riley = Riley.new(@name, row['cwd']).line
        Compact.new(riley, transcript.asks, clean).call
      end

      private

      def local(row)
        @local || Local.new(@name, row['cwd']).path
      end
    end
  end
end
