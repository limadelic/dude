require_relative '../../env'
require_relative '../place'

module Dude
  module Dudes
    module Birth
      module StartFolder
        def self.of(name, dom, registry)
          return dom_folder(registry.doms[dom] || {}) if dom

          home = registry.roster.dig(name, 'home')
          Place.start(home) if home
        end

        def self.dom_folder(row)
          row['label'] ? Env.expand(row['label']) : row['path']
        end
      end
    end
  end
end
