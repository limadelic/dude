require_relative 'locals'
require_relative 'profanity'
require_relative 'riley'
require_relative 'riley_section'
require_relative 'ruling'
require_relative 'section'

module Dude
  module Local
    class Edits
      HEADING = '## Rulings'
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
        kept = RileySection.new(remove(original, cuts)).edit(*riley)
        adds.reduce(kept) do |lines, (key, words)|
          upsert(lines, key, Ruling.line(key, words))
        end
      end

      def upsert(lines, key, ruling)
        rulings = Locals.new(lines).rulings
        matches = rulings.select { |i| key_of(lines[i]) == key }
        return add(lines, ruling) if matches.empty?

        lines.reject.with_index { |_, i| matches.include?(i) }
          .insert(matches.first, ruling)
      end

      def add(lines, ruling)
        lines.dup.insert(Locals.new(lines).outside(position(lines)), ruling)
      end

      def read
        File.read(@path).split("\n")
      rescue SystemCallError
        nil
      end

      def remove(lines, cuts)
        cuts.reduce(lines) do |kept, cut|
          rulings = Locals.new(kept).rulings
          index = rulings.find { |i| bare(kept[i]) == bare(cut) }
          index ? kept[0...index] + kept[index + 1..] : kept
        end
      end

      def position(lines)
        riley = Section.new(lines, RileySection::HEADING).start
        rulings = Section.new(lines, HEADING)
        return key_end(lines, riley) if riley && riley_first?(riley, rulings)
        return lines.length unless rulings.start

        key_end(lines, rulings.stop, rulings.start)
      end

      def riley_first?(riley, rulings)
        !rulings.start || riley < rulings.start
      end

      def key_end(lines, stop, from = 0)
        keyed = Locals.new(lines).rulings.select do |i|
          (from...stop).cover?(i) && key_of(lines[i])
        end.last
        keyed ? keyed + 1 : stop
      end
    end
  end
end
