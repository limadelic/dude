require_relative '../transcript/dude_registry'

module Dude
  module Helpers
    def self.registry = Registry

    module Registry
      LOADED = Transcript::DudeRegistry.new.tap(&:load)

      def self.loaded = LOADED
    end
  end
end
