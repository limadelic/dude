require_relative 'format'
require_relative '../clock'

module Dude
  module StatusLine
    class RateLimit
      include Dude::StatusLine::Format
      COLORS = Dude::StatusLine::Format::COLORS

      def initialize(used_pct:, resets_at:, window_len:, emoji:, band: nil,
        clock: Clock)
        @used_pct = used_pct
        @resets_at, @window_len = resets_at, window_len
        @emoji = emoji
        @band = band
        @clock = clock
      end

      def to_s
        elapsed = @window_len - (@resets_at - @clock.now.to_i)
        elapsed_pct = clamp(elapsed * 100 / @window_len.to_f)
        ratio = elapsed_pct <= 0 ? 0 : @used_pct / elapsed_pct.to_f
        color = ratio_color(ratio)
        bar(clamp(@used_pct), @emoji, color: color, band: @band)
      end

      private

      def ratio_color(ratio)
        case ratio
        when 0..1.0 then COLORS[:green]
        when 1.0..2.0 then COLORS[:yellow]
        else COLORS[:red]
        end
      end
    end
  end
end
