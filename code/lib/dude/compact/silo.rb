require_relative '../compact'
require_relative 'agents'
require_relative 'clean'
require_relative 'transcript'
require_relative 'riley'

module Dude
  class Compact
    class Silo
      def initialize(name)
        @name = name
      end

      def call
        row = Agents.new(@name).find
        transcript = Transcript.new(row['sessionId'])
        clean = Clean.new(Clean.cache(transcript.find))
        riley = Riley.new(@name, row['cwd']).line
        Compact.new(riley, transcript.asks, clean).call
      end
    end
  end
end
