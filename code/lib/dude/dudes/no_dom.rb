module Dude
  module Dudes
    class NoDom
      HEADING = '❔ no dom'

      def initialize(doms)
        @heading = doms.empty? ? nil : HEADING
      end

      def roster(pairs)
        pairs.empty? ? [] : [[nil, pairs.sort_by(&:first)]]
      end

      def live(pairs)
        pairs.empty? ? [] : [[@heading, pairs]]
      end
    end
  end
end
