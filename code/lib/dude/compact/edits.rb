require_relative 'riley'

module Dude
  class Compact
    class Edits
      HEADING = '## Rulings'
      RILEY_HEADING = '## Riley'
      SECTION = /\A#+ /
      CUT = /\ACUT (.+)\z/
      ADD = /\AADD (\d+)\z/
      NEWLINE = "\n"

      def initialize(path)
        @path = path
      end

      def apply(lines, rulings)
        return if @path.nil?

        change(cuts(lines), adds(lines, rulings))
      end

      private

      def cuts(lines)
        kept = lines.filter_map { |line| line.strip[CUT, 1] }
        kept.reject { |cut| cut.match?(Riley::LINE) || quoted?(cut) }
      end

      def quoted?(cut)
        cut.include?('the human') && cut.include?('"')
      end

      def adds(lines, rulings)
        lines.filter_map { |line| pick(rulings, line.strip[ADD, 1]) }
      end

      def pick(items, number)
        position = number.to_i
        items[position - 1] if position.positive?
      end

      def change(cuts, adds)
        original = read
        return unless original

        edited = add(remove(original, cuts), adds)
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
        lines.dup.insert(position(lines), *adds)
      end

      def position(lines)
        last = lines.rindex { |line| line.match?(SECTION) }
        return last if last && lines[last].strip == RILEY_HEADING

        rulings = lines.index(HEADING)
        rulings ? rulings + 1 : lines.length
      end
    end
  end
end
