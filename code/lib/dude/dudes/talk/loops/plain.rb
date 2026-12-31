require_relative 'interval'

module Dude
  module Dudes
    module Talk
      module Loops
        class Plain
          LOOP = /\bloop\b/i

          def initialize(text)
            @text = text.to_s
          end

          def carries?(prompt)
            at = @text.index(prompt)
            return false unless at

            tail(@text[at + prompt.length..]) && head(@text[0...at])
          end

          private

          def tail(text) = Interval.rest?(text.delete('.,!').strip)

          def head(text)
            text = text.strip
            Interval.rest?(text) || text.end_with?(':') || loop_end?(text)
          end

          def loop_end?(text)
            at = text.rindex(LOOP)
            at && Interval.rest?(text[at + 4..].sub(/[:,]\z/, '').strip)
          end
        end
      end
    end
  end
end
