require_relative 'riley'

module Dude
  class Compact
    class Edits
      HEADING = '## Rulings'
      TITLE = /\A# /
      CUT = /\ACUT (.+)\z/
      ADD = /\AADD (\d+)\z/
      ORDER = /\ARILEY(\+?) (\d+)\z/
      RILEY_PREFIX = '- Riley: '
      NEWLINE = "\n"

      def initialize(path)
        @path = path
      end

      def apply(lines, rulings, asks)
        return if @path.nil?

        change(cuts(lines), adds(lines, rulings), riley_order(lines, asks))
      end

      private

      def cuts(lines)
        kept = lines.filter_map { |line| line.strip[CUT, 1] }
        kept.reject { |cut| cut.match?(Riley::LINE) }
      end

      def adds(lines, rulings)
        lines.filter_map { |line| pick(rulings, line.strip[ADD, 1]) }
      end

      def pick(items, number)
        position = number.to_i
        items[position - 1] if position.positive?
      end

      def riley_order(lines, asks)
        lines.filter_map do |line|
          match = ORDER.match(line.strip)
          text = match && pick(asks, match[2])&.tr(NEWLINE, ' ')
          [match[1] == '+', text] unless text.to_s.empty?
        end.first
      end

      def change(cuts, adds, order)
        original = read
        return unless original

        edited = place_riley(add(remove(original, cuts), adds), order)
        return if edited == original

        File.write(@path, "#{edited.join(NEWLINE)}#{NEWLINE}")
      end

      def read
        File.read(@path).split(NEWLINE)
      rescue SystemCallError
        nil
      end

      def remove(lines, cuts)
        cuts.reduce(lines) do |kept, cut|
          index = kept.index(cut)
          index ? kept[0...index] + kept[index + 1..] : kept
        end
      end

      def add(lines, adds)
        return lines if adds.empty?

        index = lines.index(HEADING)
        return lines + [HEADING, *adds] unless index

        lines.dup.insert(index + 1, *adds)
      end

      def place_riley(lines, order)
        return lines unless order

        index = lines.index { |line| line.match?(Riley::LINE) }
        return insert_riley(lines, order.last) unless index

        replace_riley(lines, index, *order)
      end

      def replace_riley(lines, index, append, text)
        edited = lines.dup
        edited[index] = riley_line(lines[index], append, text)
        edited
      end

      def riley_line(current, append, text)
        append ? "#{current.rstrip} #{text}" : "#{RILEY_PREFIX}#{text}"
      end

      def insert_riley(lines, text)
        index = lines.index { |line| line.match?(TITLE) }
        lines.dup.insert(index ? index + 1 : 0, "#{RILEY_PREFIX}#{text}")
      end
    end
  end
end
