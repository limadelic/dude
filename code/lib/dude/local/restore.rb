require_relative 'clean'
require_relative 'size'
require_relative 'stamp'

module Dude
  module Local
    class Restore
      HEADER = "The human's own words before this compaction, newest last:"
      LIMIT = 10_000
      NEWLINE = "\n"
      MISSING = 'no local'

      def initialize(riley, asks, clean, local = nil)
        @riley = riley
        @asks = asks
        @clean = clean
        @local = local
      end

      def call
        budget = LIMIT - Size.of(head.join(NEWLINE))
        entries = within(newest_entries, budget).reverse
        body = tidy(entries, budget)
        head + body
      end

      private

      def head
        [@riley.line, missing, HEADER].compact
      end

      def missing
        "#{MISSING} #{@local}" if @local && !File.exist?(@local)
      end

      def tidy(entries, budget)
        cleaned = @clean.call(entries)
        return [Clean::FAILED] unless cleaned

        return cleaned if cleaned.sum { |row| cost(row) } <= budget

        [Size.cut(cleaned.join(NEWLINE), budget)].reject(&:empty?)
      end

      def newest_entries
        @asks.sort_by(&:time).reverse.map { |ask| [ask.uuid, row(ask)] }
      end

      def within(entries, budget)
        used = 0
        kept = entries.take_while { |(_, row)| (used += cost(row)) <= budget }
        return kept if kept.any? || entries.empty?

        text = Size.cut(entries.first.last, budget - 1)
        text.empty? ? [] : [[nil, text]]
      end

      def cost(row)
        Size.of(row) + 1
      end

      def row(ask)
        "#{Stamp.new(ask.time.localtime).call} #{ask.text}"
      end
    end
  end
end
