require_relative '../../dudes/dom/don_name'

module Dude
  module Interface
    module Target
      class Sets
        DonName = Dudes::Dom::DonName

        def initialize(sources, registry)
          @sources = sources
          @registry = registry
        end

        def call(selector)
          selector.filters.map { |word| names(word) } + dons(selector)
        end

        def minus(selector)
          selector.minus.map do |clause|
            {
              type: clause.type, forks: clause.forks?, sets: call(clause),
              **clause.options
            }
          end
        end

        private

        def names(word)
          @sources[word].names(@registry)
        end

        def dons(selector)
          selector.dons.map { |dom| [don_of(dom)] }
        end

        def don_of(dom)
          DonName.new(dom, @registry).call
        end
      end
    end
  end
end
