require_relative 'format'

module Dude
  module StatusLine
    class Context
      include Dude::StatusLine::Format

      EMOJI = '🧠'
      CELLS = 9
      LO = 33
      HI = 66

      def initialize(context_percentage, base_percentage = 0)
        @context_percentage = context_percentage
        @base_percentage = base_percentage
      end

      def to_s
        return plain_bar if base_cells.zero?

        emoji_with_band(EMOJI, total_color, JETBRAINS ? ' ' : '', segments, nil)
      end

      private

      def plain_bar
        bar(@context_percentage, EMOJI, lo: LO, hi: HI)
      end

      def segments
        empty = '░' * (CELLS - filled_cells)
        "#{base_segment}#{total_color}#{'█' * growth_cells}#{empty}"
      end

      def base_segment
        "#{BG_MAP[base_color]}#{' ' * base_cells}#{COLORS[:reset]}"
      end

      def base_cells
        [bar_filled(@base_percentage), filled_cells].min
      end

      def growth_cells
        filled_cells - base_cells
      end

      def filled_cells
        bar_filled(@context_percentage)
      end

      def base_color
        color_for_pct(clamp(@base_percentage), LO, HI)
      end

      def total_color
        color_for_pct(clamp(@context_percentage), LO, HI)
      end
    end
  end
end
