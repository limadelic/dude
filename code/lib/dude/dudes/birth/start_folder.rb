require_relative '../../homes'

module Dude
  module Dudes
    module Birth
      module StartFolder
        def self.of(name, dom, registry)
          return registry.doms.dig(dom, 'path') if dom

          home = registry.roster.dig(name, 'home')
          Homes.start(home) if home
        end
      end
    end
  end
end
