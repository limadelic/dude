require_relative '../../homes'

module Dude
  module Dudes
    def self.start_folder = Birth.start_folder

    module Birth
      def self.start_folder = StartFolder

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
