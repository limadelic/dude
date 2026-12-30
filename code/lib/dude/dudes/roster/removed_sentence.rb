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
          return back("dude dom #{dom} -rm") if dom_gone?

          back("dude #{@name} on")
        end

        private

        def back(cmd) = "#{@name} is removed, bring it back with: #{cmd}"

        def removed? = @registry.removed_rows.key?(@name)

        def dom = @registry.removed_rows.dig(@name, 'dom')

        def dom_gone? = @registry.all_doms.dig(dom, 'removed')
      end
    end
  end
end
