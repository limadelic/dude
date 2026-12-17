require_relative 'local/block'
require_relative 'local/warnings'

module Dude
  class Compact
    HEADER = "The human's own words before this compaction, newest last:"
    MONTHS = %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec]
    LIMIT = 10_000
    NEWLINE = "\n"
    MISSING = 'no local'

    def self.local(session_id, cwd)
      Dude::Local::Resolver.new(
        { 'session_id' => session_id, 'cwd' => cwd },
        File.join(Dir.home, '.claude')
      ).path
    end

    def self.block(session_id, cwd)
      input = { 'session_id' => session_id, 'cwd' => cwd }
      claude = File.join(Dir.home, '.claude')
      [
        Dude::Local::Block.new(input, claude).call,
        *Dude::Local::Warnings.new(input, claude).call
      ].join(NEWLINE)
    end

    def initialize(riley, asks, clean, local = nil, block = nil)
      @riley = riley
      @asks = asks
      @clean = clean
      @local = local
      @block = block
    end

    def call
      budget = LIMIT - units(head.join(NEWLINE))
      entries = within(newest_entries, budget).reverse
      body = tidy(entries, budget)
      head + body
    end

    private

    def head
      [@block, @riley.line, missing, HEADER].compact
    end

    def missing
      "#{MISSING} #{@local}" if @local && !File.exist?(@local)
    end

    def tidy(entries, budget)
      cleaned = @clean.call(entries)
      cleaned.sum { |row| cost(row) } <= budget ? cleaned : entries.map(&:last)
    end

    def newest_entries
      @asks.sort_by(&:time).reverse.map { |ask| [ask.uuid, row(ask)] }
    end

    def within(entries, budget)
      used = 0
      kept = entries.take_while { |(_, row)| (used += cost(row)) <= budget }
      return kept if kept.any? || entries.empty?

      text = cut(entries.first.last, budget - 1)
      text.empty? ? [] : [[nil, text]]
    end

    def cost(row)
      units(row) + 1
    end

    def cut(text, limit)
      used = 0
      text.each_char.take_while { |char| (used += width(char)) <= limit }.join
    end

    def units(text)
      text.each_char.sum { |char| width(char) }
    end

    def width(char)
      char.ord > 0xFFFF ? 2 : 1
    end

    def row(ask)
      "#{stamp(ask.time.localtime)} #{ask.text}"
    end

    def stamp(time)
      "#{MONTHS[time.month - 1]} #{time.day} #{clock(time)}"
    end

    def clock(time)
      hour = time.hour % 12
      hour = 12 if hour.zero?
      format('%d:%02d %s', hour, time.min, time.hour < 12 ? 'AM' : 'PM')
    end
  end
end
