require_relative 'names/at_name'

module Dude
  module Interface
    module Grammar
      class OnOffDude
        ON_OFF = %w[on off]

        def initialize(registry, switches, at)
          @registry = registry
          @switches = switches
          @at = at
        end

        def taken?(group, word, rest)
          name = group.join(' ')
          return false if @at.marked?(group)
          return @at.plain?(group) unless dude?(name)

          on_off?(word, rest) && @switches.include?(name)
        end

        private

        def dude?(name)
          @registry.roster.key?(name) || @registry.restorable.include?(name)
        end

        def on_off?(word, rest) = ON_OFF.include?(word) && rest.empty?
      end
    end
  end
end
