module Dude
  module Dudes
    module Talk
      module Loops
        class Stop
          WORDS = %w[
            stop kill end cancel delete remove drop cut quit off
            para quita mata borra
          ].freeze
          WORD = /\bloops?\b/i
          NAMES = WORDS.join('|')
          STOP = /\b(?:#{NAMES})\b/i
          NEGATION = /\b(?:do\s+not|don['’]t|never|no)\s+(?:\w+\s+)?/i
          NEGATED = /#{NEGATION}(?:#{NAMES})\b/i
          ASK = /\A\s*(?:why|how|when|did|does|is)\b/i

          def self.order?(text)
            WORD.match?(text) && !ASK.match?(text) &&
              STOP.match?(text.gsub(NEGATED, ''))
          end

          def self.ordered?(found)
            kind, text = found[:last]
            kind == :loop || order?(text.to_s)
          end
        end
      end
    end
  end
end
