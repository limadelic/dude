require_relative '../../homes'

module Dude
  module Dudes
    module Birth
      module StartFolder
        def self.of(name, dom, registry)
          return dom_folder(registry.doms[dom] || {}) if dom

          home = registry.roster.dig(name, 'home')
          Homes.start(home) if home
        end

        def self.dom_folder(row)
          row['label'] ? File.expand_path(row['label']) : row['path']
        end
      end
    end
  end
end
