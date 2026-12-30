require_relative 'format'
require_relative '../../../clock'

module Dude
  module Interface
    class Bar
      module Line
        class RateLimit
          include Format

          def initialize(used_pct:, resets_at:, window_len:, emoji:, band: nil)
            @used_pct = used_pct
            @resets_at, @window_len = resets_at, window_len
            @emoji = emoji
            @band = band
          end

          def to_s
            elapsed = @window_len - (@resets_at - Clock.now.to_i)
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
  end
end
