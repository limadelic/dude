module Dude
  module Dudes
    class NoDom
      HEADING = '❔ no dom'

      def initialize(doms)
        @heading = doms.empty? ? nil : HEADING
      end

      def head(roster, live)
        rows = (@heading ? roster : roster + live).sort_by(&:first)
        rows.empty? ? [] : [[nil, rows]]
      end

      def tail(live)
        return [] if @heading.nil? || live.empty?

        [[@heading, live.sort_by(&:first)]]
      end
    end
  end
end
