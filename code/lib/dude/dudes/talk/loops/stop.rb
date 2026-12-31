module Dude
  module Dudes
    module Talk
      module Loops
        class Stop
          WORDS = %w[
            stop kill end cancel delete remove drop cut quit off
            para quita mata borra
          ].freeze
          WORD = /\bloop\b/i
          STOP = /\b(?:#{WORDS.join('|')})\b/i
          NEGATED = /\b(?:do\s+not|don't|never|no)\s+(?:#{WORDS.join('|')})\b/i

          def self.order?(text)
            WORD.match?(text) && STOP.match?(text.gsub(NEGATED, ''))
          end
        end
      end
    end
  end
end
