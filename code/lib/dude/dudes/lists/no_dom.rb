module Dude
  module Dudes
    module Lists
      class NoDom
        HEADING = '❔ no dom'

        def initialize(doms)
          @heading = doms.empty? ? nil : HEADING
        end

        def head(pairs)
          return [] if @heading

          block(nil, pairs)
        end

        def tail(pairs)
          return [] unless @heading

          block(@heading, pairs)
        end

        private

        def block(heading, pairs)
          return [] if pairs.empty?

          [[heading, pairs.sort_by(&:first)]]
        end
      end
    end
  end
end
