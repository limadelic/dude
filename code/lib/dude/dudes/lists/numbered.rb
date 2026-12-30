module Dude
  module Dudes
    module Lists
      class Numbered
        def initialize(blocks)
          @blocks = blocks
          @width = blocks.sum { |_header, pairs| pairs.size }.to_s.size
        end

        def call
          counter = (1..).each
          @blocks.map do |header, pairs|
            [header, pairs.map { |name, line| [name, number(counter, line)] }]
          end
        end

        def rows
          @blocks.flat_map do |_header, pairs|
            pairs.map { |name, _line, id| [name, id] }
          end
        end

        private

        def number(counter, line)
          "  #{counter.next.to_s.ljust(@width)}#{line}"
        end
      end
    end
  end
end
