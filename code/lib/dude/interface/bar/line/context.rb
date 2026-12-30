require_relative 'format'

module Dude
  module Interface
    class Bar
      module Line
        class Context
          include Format

          EMOJI = '🧠'
          CELLS = 9
          LO = 33
          HI = 66

          def initialize(context_percentage, base_percentage = 0)
            @context_percentage = context_percentage
            @base_percentage = base_percentage
          end

          def to_s
            band_bar(
              EMOJI, total_color, jetbrains? ? ' ' : '', segments, nil
            )
          end

          private

          def segments
            empty = '░' * (CELLS - total_cells)
            "#{'█' * solid_cells}#{'▓' * shaded_cells}#{empty}"
          end

          def solid_cells
            cells.first
          end

          def shaded_cells
            cells.last - cells.first
          end

          def total_cells
            cells.last
          end

          def cells
            @cells ||= begin
              total = bar_filled(@context_percentage)
              solid = [bar_filled(@base_percentage), total].min
              grown? && solid == total ? grow(solid) : [solid, total]
            end
          end

          def grow(solid)
            solid = [solid, CELLS - 1].min
            [solid, solid + 1]
          end

          def grown? = @context_percentage > @base_percentage

          def total_color
            pct_color(@context_percentage, LO, HI)
          end
        end
      end
    end
  end
end
