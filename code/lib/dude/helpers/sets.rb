require_relative '../dom/don_name'
require_relative '../silo/colored'

module Dude
  module Helpers
    class Sets
      def initialize(
        sources, registry, colored = Dude::Silo::Colored.new(registry)
      )
        @sources = sources
        @registry = registry
        @colored = colored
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
        return @colored.names if word == 'color'

        @sources.fetch(word).rows.map(&:first)
      end

      def dons(selector)
        selector.dons.map { |dom| [don_of(dom)] }
      end

      def don_of(dom)
        Dude::Dom::DonName.new(dom, @registry).call
      end
    end
  end
end
