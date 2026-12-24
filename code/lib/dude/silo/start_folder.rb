module Dude
  module Silo
    module StartFolder
      def self.of(name, dom, registry)
        return registry.doms.dig(dom, 'path') if dom

        home = registry.roster.dig(name, 'home')
        home&.delete_suffix("/.claude/silos/#{name}")
      end
    end
  end
end
