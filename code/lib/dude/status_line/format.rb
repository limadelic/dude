module Dude
  module StatusLine
    module Format
      COLORS = {
        red: "\033[31m",
        green: "\033[32m",
        yellow: "\033[38;5;226m",
        reset: "\033[0m",
        bg_green: "\033[42m",
        bg_red: "\033[41m",
        bg_yellow: "\033[48;5;226m"
      }

      DIGIT_SUPERSCRIPTS = {
        '0' => '⁰', '1' => '¹', '2' => '²', '3' => '³', '4' => '⁴', '5' => '⁵',
        '6' => '⁶', '7' => '⁷', '8' => '⁸', '9' => '⁹'
      }
      BG_MAP = {
        "\033[32m" => "\033[42m",
        "\033[38;5;226m" => "\033[48;5;226m",
        "\033[31m" => "\033[41m"
      }
      WHITE = "\033[97m"
      def jetbrains?
        ENV['TERMINAL_EMULATOR'] == 'JetBrains-JediTerm'
      end

      def clamp(value)
        [[value.to_i, 0].max, 100].min
      end

      def color_for_pct(pct, lo = 33, hi = 66)
        pct < lo ? COLORS[:green] : (pct <= hi ? COLORS[:yellow] : COLORS[:red])
      end

      def bar(pct, emoji, lo: 33, hi: 66, color: nil, band: nil,
        jetbrains: jetbrains?)
        filled = bar_filled(pct)
        col = color || color_for_pct(clamp(pct), lo, hi)
        pad = jetbrains ? ' ' : ''
        bars = bar_segments(filled)
        emoji_with_band(emoji, col, pad, bars, band)
      end

      def emoji_with_band(emoji, col, pad, bars, band)
        bg = band == :yellow ? COLORS[:bg_yellow] : COLORS[:bg_red] if band
        return "#{col}#{emoji}#{pad} #{bars}#{COLORS[:reset]}" unless bg

        "#{bg}#{emoji} #{COLORS[:reset]}#{col}#{pad}#{bars}" \
        "#{COLORS[:reset]}"
      end

      def bar_filled(pct)
        filled = (clamp(pct) * 9 / 100.0).round
        filled < 1 && clamp(pct) > 0 ? 1 : filled
      end

      def bar_segments(filled)
        "#{'█' * filled}#{'░' * (9 - filled)}"
      end

      def emoji_str(emoji, color, sup, jetbrains: jetbrains?)
        pad = jetbrains ? ' ' : ''
        "#{color}#{emoji}#{pad}#{sup}#{COLORS[:reset]}"
      end

      def emoji_group(emoji, count, active, color, jetbrains: jetbrains?)
        sup = format_superscript(count)
        pad = jetbrains ? ' ' : ''
        fg = color == COLORS[:yellow] ? "\033[30m" : WHITE
        active ? "#{BG_MAP[color]}#{fg}#{emoji}#{pad}#{sup}#{COLORS[:reset]}" :
               emoji_str(emoji, color, sup, jetbrains: jetbrains)
      end

      def format_superscript(count)
        return count if count.is_a?(String)

        count.to_s.each_char.map { |d| DIGIT_SUPERSCRIPTS[d] }.join
      end

      def percentage(part, total)
        total.zero? ? 0 : part * 100 / total
      end

      def self.strip(str)
        str.gsub(/\033\[[^m]*m/, '')
      end
    end
  end
end
