require_relative '../status_line/format'
require_relative 'state'
require_relative 'phase'
require_relative '../clock'

module Dude
  module Pomo
    def self.pomo(...) = Pomo.new(...)

    class Pomo
      include Dude::StatusLine::Format

      POMO_TYPES = {
        'long break' => [900, '🍏', :green],
        'break' => [300, '🍏', :green],
        'default' => [1500, '🍅', :red]
      }

      def initialize(state: State.new, now: Clock.now.to_i)
        @state = state
        @now = now
      end

      def to_s
        label, end_time = @state.read
        return nil unless end_time&.> @now
        return paused_line if label == 'paused'

        render_bar(label, end_time)
      end

      def paused_line = "#{COLORS[:red]}🍅 paused#{COLORS[:reset]}"

      def render_bar(label, end_time)
        total, icon, color_key = pomo_config(label)
        color = COLORS[color_key]
        bar(pomo_pct(total, end_time), icon, color: color) rescue nil
      end

      private

      def pomo_config(label)
        return POMO_TYPES[label] if POMO_TYPES[label]

        key = Phase.named(label)&.break? ? 'break' : 'default'
        POMO_TYPES[key]
      end

      def pomo_pct(total, end_time)
        ((total - (end_time - @now)) * 100 / total).round
      end
    end
  end
end
