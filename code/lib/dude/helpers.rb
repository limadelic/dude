require_relative 'transcript/silo_registry'

module Dude
  module Helpers
    REGISTRY = Dude::Transcript::SiloRegistry.new.tap(&:load)

    def self.registry = REGISTRY
  end
end
