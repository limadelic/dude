require_relative 'riley'

module Dude
  class Compact
    class Edits
      HEADING = '## Rulings'
      RILEY_HEADING = '## Riley'
      SECTION = /\A#+ /
      CUT = /\ACUT (.+)\z/
      ADD = /\AADD (\d+)\z/
      RAW = /: "(.*)"\z/m
      REPLACE = /\ARILEY (\d+)\z/
      APPEND = /\ARILEY\+ (\d+)\z/
      NEWLINE = "\n"

      def initialize(path)
        @path = path
      end

      def apply(lines, rulings)
        return if @path.nil?

        change(cuts(lines), riley(lines, rulings), adds(lines, rulings))
      end

      private

      def riley(lines, rulings)
        picks = picked(lines, REPLACE, rulings)
        appends = picked(lines, APPEND, rulings)
        [picks.first, appends]
      end

      def picked(lines, pattern, rulings)
        lines.filter_map { |line| pick(rulings, line.strip[pattern, 1]) }
      end

      def cuts(lines)
        kept = lines.filter_map { |line| line.strip[CUT, 1] }
        kept.reject { |cut| cut.match?(Riley::LINE) || quoted?(cut) }
      end

      def quoted?(cut)
        cut.include?('"')
      end

      def adds(lines, rulings)
        lines.filter_map { |line| pick(rulings, line.strip[ADD, 1]) }
      end

      def pick(items, number)
        position = number.to_i
        items[position - 1] if position.positive?
      end

      def change(cuts, riley, adds)
        original = read
        return unless original

        edited = edit(original, cuts, riley, adds)
        return if edited == original

        File.write(@path, "#{edited.join(NEWLINE)}#{NEWLINE}")
      end

      def edit(original, cuts, riley, adds)
        kept = riley_edit(remove(original, cuts), *riley)
        add(kept, fresh(kept, adds))
      end

      def riley_edit(lines, replace, appends)
        start = lines.index { |line| line.strip == RILEY_HEADING }
        return lines unless start && (replace || appends.any?)

        stop = section_end(lines, start)
        body = replace ? [replace] : rows(lines[start + 1...stop])
        lines[0..start] + body + appends + gap(lines, stop) + lines[stop..]
      end

      def section_end(lines, start)
        following = lines[(start + 1)..].index { |line| line.match?(SECTION) }
        following ? start + 1 + following : lines.length
      end

      def rows(lines)
        lines.reject { |line| line.strip.empty? }
      end

      def gap(lines, stop)
        stop < lines.length ? [''] : []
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

      def fresh(lines, adds)
        content = lines.join(NEWLINE)
        adds.reject { |ruling| content.include?(quoted(ruling)) }
      end

      def quoted(ruling)
        raw = ruling[RAW, 1]
        raw ? "\"#{raw}\"" : ruling
      end

      def position(lines)
        rulings = lines.index(HEADING)
        return section_end(lines, rulings) if rulings

        lines.index { |line| line.strip == RILEY_HEADING } || lines.length
      end
    end
  end
end
