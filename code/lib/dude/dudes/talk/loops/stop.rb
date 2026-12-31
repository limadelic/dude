module Dude
  module Dudes
    module Talk
      module Loops
        class Stop
          WORDS = %w[
            stop kill cancel delete remove drop cut quit rm
            quita mata borra
          ].freeze
          ENDS = 'end\s+(?:the|it|this|that|them|all|your|loops?)'
          NAMES = "#{WORDS.join('|')}|#{ENDS}"
          PARA = /(?:\A|[[:punct:]])\s*para\b/i
          WORD = /\bloops?\b/i
          TURN = /\b(?:turn|switch|shut)\s+(?:\w+\s+)*off\b/i
          LOOP_OFF = /loops?\s+(?!is\b)(?:\w+\s+){0,2}off\b/i
          STOP = /\b(?:#{NAMES})\b|#{PARA}|#{TURN}|#{LOOP_OFF}/i
          NOT = %q(do[ \t]+not|never|no|not|\w+n['’]t)
          NEGATION = /\b(?:#{NOT})[ \t]+(?:\w+[ \t]+)*/i
          NEGATED = /#{NEGATION}(?:#{NAMES}|para|off)\b/i
          QUESTION = %w[why how when did does is should what who are which]
          ASK = /\A\s*(?:#{QUESTION.join('|')})\b/i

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
