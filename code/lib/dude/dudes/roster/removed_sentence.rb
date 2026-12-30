module Dude
  module Dudes
    class Roster
      class RemovedSentence
        def initialize(name, registry)
          @name = name
          @registry = registry
        end

        def call
          return "no dude named #{@name}" unless removed?

          "#{@name} is removed, bring it back with: dude #{@name} on"
        end

        private

        def removed? = @registry.removed_rows.key?(@name)
      end
    end
  end
end
