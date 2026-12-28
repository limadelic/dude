require_relative '../transcript/dude_registry'

module Dude
  module Helpers
    module Registry
      LOADED = Transcript.registry.tap(&:load)

      def self.loaded = LOADED
    end
  end
end
