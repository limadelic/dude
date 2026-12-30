require_relative 'items'
require_relative '../key/section'

module Dude
  module Local
    module Section
      class ItemEdit
        Section = Key::Section
        LEVEL = '##'
        DEPTH = '#{1,2}'
        KEY = /\A- (\S+): /

        def initialize(text, heading)
          @lines = text.lines
          @heading = heading
        end

        def missing(numbers) = numbers.find { |number| position(number).nil? }

        def cut(numbers)
          gone = numbers.map { |number| position(number) }
          kept = items.groups.reject.with_index { |_, at| gone.include?(at) }
          join(kept)
        end

        def change(number, words)
          at = position(number)
          groups = items.groups.map.with_index do |group, index|
            index == at ? retitled(group, words) : group
          end
          join(groups)
        end

        private

        def retitled(group, words)
          head, *rest = group
          key = head[KEY, 1]
          prefix = key ? "#{key}: " : ''
          [items.mark("#{prefix}#{words}\n"), *rest]
        end

        def items = @items ||= Items.new(body)

        def position(number)
          number.positive? ? items.positions[number - 1] : nil
        end

        def span = @span ||= Section.new(@lines, @heading, LEVEL, DEPTH).body

        def rows = @lines[span]

        def lead = rows.take_while { |line| blank?(line) }.size

        def body
          rows.drop(lead).reverse.drop_while { |line| blank?(line) }.reverse
        end

        def trail = rows.drop(lead + body.size)

        def blank?(line) = line.strip.empty?

        def join(groups)
          lines = groups.flatten(1)
          head = @lines[0...span.begin]
          tail = @lines[span.end..]
          [*head, *rows.take(lead), *lines, *trail, *tail].join
        end
      end
    end
  end
end
