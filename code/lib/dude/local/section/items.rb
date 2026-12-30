module Dude
  module Local
    module Section
      class Items
        MARK = '- '
        GAP = '  '

        def initialize(lines)
          @lines = lines
        end

        def items
          groups.select { |group| item?(group.first) }
        end

        def numbered
          width = items.size.to_s.size
          numbers = (1..).each
          groups.flat_map do |group|
            item?(group.first) ? shown(group, numbers.next, width) : group
          end
        end

        def groups
          @lines.slice_when { |before, line| !row?(before, line) }.to_a
        end

        def positions
          groups.each_index.select { |index| item?(groups[index].first) }
        end

        def mark(text) = "#{MARK}#{text}"

        private

        def row?(before, line)
          indented?(line) && (item?(before) || indented?(before))
        end

        def indented?(line) = line.start_with?(' ')

        def item?(line) = line.start_with?(MARK)

        def shown(group, number, width)
          head, *rows = group
          text = label(number, width) + head.delete_prefix(MARK)
          [text, *rows.map { |row| under(row, width) }]
        end

        def label(number, width) = "#{number.to_s.ljust(width)}#{GAP}"

        def under(row, width)
          return row if row.strip.empty?

          "#{' ' * (width + GAP.size)}#{row.delete_prefix(GAP)}"
        end
      end
    end
  end
end
