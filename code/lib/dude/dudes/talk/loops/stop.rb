module Dude
  module Dudes
    module Talk
      module Loops
        class Stop
          WORDS = %w[
            stop kill cancel delete remove drop cut quit
            para quita mata borra
          ].freeze
          ENDS = 'end\s+(?:the|it|this|that|them|all|your|loops?)'
          NAMES = "#{WORDS.join('|')}|#{ENDS}"
          WORD = /\bloops?\b/i
          TURN = /\b(?:turn|switch|shut)\s+(?:\w+\s+)*off\b/i
          LOOP_OFF = /loops?\s+(?:\d+\s+)?off\b/i
          STOP = /\b(?:#{NAMES})\b|#{TURN}|#{LOOP_OFF}/i
          NEGATION = /\b(?:do\s+not|don['’]t|never|no)\s+(?:\w+\s+)*/i
          NEGATED = /#{NEGATION}(?:#{NAMES}|off)\b/i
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
