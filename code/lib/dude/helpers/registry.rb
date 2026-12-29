require_relative '../transcript/dude_registry'

module Dude
  module Helpers
    module Registry
      DudeRegistry = Transcript::DudeRegistry

      LOADED = DudeRegistry.new.tap(&:load)

      def self.loaded = LOADED
    end
  end
end
