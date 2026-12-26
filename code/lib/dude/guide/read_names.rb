require_relative '../transcript/dude_registry'

module Dude
  module Guide
    class ReadNames
      def initialize
        @registry = Dude::Transcript::DudeRegistry.new.tap(&:load)
      end

      def dude?(word) = @registry.roster.key?(word)
    end
  end
end
