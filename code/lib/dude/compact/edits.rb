require_relative 'riley'

module Dude
  class Compact
    class Edits
      HEADING = '## Rulings'
      CUT = /\ACUT (.+)\z/
      ADD = /\AADD (\d+)\z/
      NEWLINE = "\n"

      def initialize(path)
        @path = path
      end

      def apply(lines, rulings)
        cuts = lines.filter_map { |line| line.strip[CUT, 1] }
        cuts = cuts.reject { |cut| cut.match?(Riley::LINE) }
        adds = lines.filter_map { |line| ruling(line.strip[ADD, 1], rulings) }
        return if @path.nil? || (cuts + adds).empty?

        change(cuts, adds)
      end

      private

      def ruling(number, rulings)
        position = number.to_i
        rulings[position - 1] if position.positive?
      end

      def change(cuts, adds)
        original = read
        edited = add(remove(original, cuts), adds)
        return if edited == original

        File.write(@path, "#{edited.join(NEWLINE)}#{NEWLINE}")
      end

      def read
        File.read(@path).split(NEWLINE)
      rescue SystemCallError
        []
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
    end
  end
end
