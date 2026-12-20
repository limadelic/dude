module Dude
  module Silo
    class Predicates
      def initialize(roster, dons)
        @roster = roster
        @dons = dons
      end

      def of_dom(dom)
        ->(_name, owner) { owner == dom }
      end

      def of_live(rows)
        ->(name, _owner) { !@dons.gone?(@roster, name, rows) }
      end
    end
  end
end
