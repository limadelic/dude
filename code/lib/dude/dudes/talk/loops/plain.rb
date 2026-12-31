require_relative 'interval'

module Dude
  module Dudes
    module Talk
      module Loops
        class Plain
          LOOP = /\bloops?\b/i
          LOOP_END = /\bloops?\b(.*)\z/i
          NOT = /\b(?:do\s+not|don['’]t|never)\b/i
          ASKS = /\A(?:please\s+|\w+,\s*)?(?:can|could|will|would)\s+you\b/i
          QUESTION = /\?(?=\s|\z)/

          def initialize(text)
            @text = text.to_s
          end

          def carries?(prompt)
            at = @text.index(prompt)
            return false unless at && !asked?

            before = @text[0...at].strip
            after = @text[at + prompt.length..].delete('.,!?').strip
            tail(after) && head(before) && marked?(before, after)
          end

          private

          def asked?
            QUESTION.match?(@text) && !ASKS.match?(@text) && !task?
          end

          def task?
            before, after = @text.split(':', 2)
            after && QUESTION.match?(after) && scheduled?(before)
          end

          def scheduled?(text)
            LOOP.match?(text) || Interval.period?(text)
          end

          def tail(text) = Interval.rest?(text)

          def head(text)
            Interval.rest?(text) || loop_end?(text) || colon_loop?(text)
          end

          def loop_end?(text)
            found = LOOP_END.match(text)
            found && !NOT.match?(text[0...found.begin(0)]) &&
              Interval.rest?(found[1].sub(/[:,]\z/, '').strip)
          end

          def colon_loop?(text) = text.end_with?(':') && looped?(text)

          def marked?(before, after)
            [before, after].any? { mark?(it) } || Interval.period?(@text)
          end

          def mark?(text)
            !text.empty? && (Interval.rest?(text) || looped?(text))
          end

          def looped?(text)
            at = text.index(LOOP)
            at && !NOT.match?(text[0...at])
          end
        end
      end
    end
  end
end
