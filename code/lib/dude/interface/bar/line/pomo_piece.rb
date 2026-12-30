require_relative 'format'
require_relative '../../../pomo/state'
require_relative '../../../pomo/phase'
require_relative '../../../clock'

module Dude
  module Interface
    class Bar
      module Line
        class PomoPiece
          State = Pomo::State
          Phase = Pomo::Phase
          include Line
          include Format

          POMO_TYPES = {
            'long break' => [900, '🍏', :green],
            'break' => [300, '🍏', :green],
            'default' => [1500, '🍅', :red]
          }

          def initialize(state: State.new)
            @state = state
          end

          def to_s
            label, end_time = @state.read
            now = Clock.now.to_i
            return nil unless end_time&.> now
            return paused_line if label == 'paused'

            render_bar(label, end_time, now)
          end

          def paused_line = "#{COLORS[:red]}🍅 paused#{COLORS[:reset]}"

          def render_bar(label, end_time, now)
            total, icon, color_key = pomo_config(label)
            color = COLORS[color_key]
            bar(pomo_pct(total, end_time, now), icon, color: color) rescue nil
          end

          private

          def pomo_config(label)
            return POMO_TYPES[label] if POMO_TYPES[label]

            key = Phase.named(label)&.break? ? 'break' : 'default'
            POMO_TYPES[key]
          end

          def pomo_pct(total, end_time, now)
            ((total - (end_time - now)) * 100 / total).round
          end
        end
      end
    end
  end
end
