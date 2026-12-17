require_relative 'profanity'
require_relative 'riley'
require_relative 'ruling'

module Dude
  module Local
    class Edits
      HEADING = '## Rulings'
      RILEY_HEADING = '## Riley'
      CUT = /\ACUT (.+)\z/
      ADD = /\AADD (#{Ruling::KEY}): (.+)\z/
      REPLACE = /\ARILEY (\d+)\z/
      APPEND = /\ARILEY\+ (\d+)\z/

      def initialize(path)
        @path = path
      end

      def apply(lines, rulings)
        return if @path.nil?

        adds = keyed(lines).reject { |pair| Profanity.in?(pair.join(' ')) }
        change(cuts(lines, adds.map(&:first)), riley(lines, rulings), adds)
      end

      private

      def riley(lines, rulings)
        [picked(lines, REPLACE, rulings).first, picked(lines, APPEND, rulings)]
      end

      def picked(lines, pattern, rulings)
        lines.filter_map { |line| pick(rulings, line.strip[pattern, 1]) }
          .reject { |words| Profanity.in?(words) }
          .map { Ruling.riley(_1) }
      end

      def cuts(lines, keys)
        lines.filter_map { |line| line.strip[CUT, 1] }
          .reject { |cut| cut.match?(Riley::LINE) }
          .select { |cut| keys.include?(key_of(cut)) }
      end

      def key_of(text)
        bare(text)[/\A(#{Ruling::KEY}):/, 1]
      end

      def bare(text)
        text.strip.delete_prefix('- ').strip
      end

      def pick(items, number)
        items[number.to_i - 1] if number.to_i.positive?
      end

      def keyed(lines)
        lines.filter_map do |line|
          match = ADD.match(line.strip)
          [match[1], match[2]] if match && !match[1].casecmp?('riley')
        end
      end

      def change(cuts, riley, adds)
        original = read
        return unless original

        edited = edit(original, cuts, riley, adds)
        return if edited == original

        File.write(@path, "#{edited.join("\n")}\n")
      end

      def edit(original, cuts, riley, adds)
        kept = riley_edit(remove(original, cuts), *riley)
        adds.reduce(kept) do |lines, (key, words)|
          upsert(lines, key, Ruling.line(key, words))
        end
      end

      def upsert(lines, key, ruling)
        index = lines.index { |line| key_of(line) == key }
        return lines.dup.insert(position(lines), ruling) unless index

        lines.reject { |line| key_of(line) == key }.insert(index, ruling)
      end

      def riley_edit(lines, replace, appends)
        start = lines.index { |line| line.strip == RILEY_HEADING }
        return lines unless start && (replace || appends.any?)

        stop = section_end(lines, start)
        body = replace ? [replace] : rows(lines[start + 1...stop])
        lines[0..start] + body + appends + gap(lines, stop) + lines[stop..]
      end

      def gap(lines, stop)
        stop < lines.length ? [''] : []
      end

      def section_end(lines, start)
        following = lines[(start + 1)..].index { |line| line.match?(/\A#+ /) }
        following ? start + 1 + following : lines.length
      end

      def rows(lines)
        lines.reject { |line| line.strip.empty? }
      end

      def read
        File.read(@path).split("\n")
      rescue SystemCallError
        nil
      end

      def remove(lines, cuts)
        cuts.reduce(lines) do |kept, cut|
          index = kept.index { |line| bare(line) == bare(cut) }
          index ? kept[0...index] + kept[index + 1..] : kept
        end
      end

      def position(lines)
        riley = lines.index { |line| line.strip == RILEY_HEADING }
        rulings = lines.index(HEADING)
        return key_end(lines, riley) if riley && (!rulings || riley < rulings)
        return lines.length unless rulings

        key_end(lines, section_end(lines, rulings), rulings)
      end

      def key_end(lines, stop, from = 0)
        keyed = lines[from...stop].rindex { |line| key_of(line) }
        keyed ? from + keyed + 1 : stop
      end
    end
  end
end
