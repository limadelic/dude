require_relative '../../../terminal'

module Dude
  module Dudes
    module Talk
      module Loops
        module Line
          WIDE = Regexp.union(
            /\p{Emoji_Presentation}/, /\p{Han}/, /\p{Hangul}/,
            /\p{Hiragana}/, /\p{Katakana}/
          )

          def self.first(prompt)
            prompt.to_s.lines.map(&:strip).find { |line| !line.empty? }.to_s
          end

          def self.fit(line)
            wide = width
            wide ? cut(line, wide) : line
          end

          def self.cut(line, wide)
            used = 0
            kept = line.each_char.take_while do |char|
              (used += char.match?(WIDE) ? 2 : 1) <= wide
            end
            kept.join
          end

          def self.width
            Terminal.width
          end
        end
      end
    end
  end
end
