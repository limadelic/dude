require_relative '../status_line/format'
require_relative 'state'
require_relative 'phase'

module Dude
  module Pomo
    class Pomo
      include Dude::StatusLine::Format

      POMO_TYPES = {
        'long break' => [900, '🍏', :green],
        'break' => [300, '🍏', :green],
        'default' => [1500, '🍅', :red]
      }

      def to_s
        label, end_time = State.new.read
        return nil unless end_time&.> Time.now.to_i
        return render_paused if label == 'paused'

        render_bar(label, end_time)
      end

      def render_paused = "#{COLORS[:red]}🍅 paused#{COLORS[:reset]}"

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
        ((total - (end_time - Time.now.to_i)) * 100 / total).round
      end
    end
  end
end
