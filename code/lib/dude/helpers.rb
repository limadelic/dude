require_relative 'transcript/dude_registry'

module Dude
  module Helpers
    REGISTRY = Dude::Transcript::DudeRegistry.new.tap(&:load)

    def self.registry = REGISTRY
  end
end
