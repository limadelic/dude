require_relative '../compact'
require_relative 'agents'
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
        asks = Transcript.new(row['sessionId']).asks
        Compact.new(Riley.new(@name, row['cwd']).line, asks).call
      end
    end
  end
end
