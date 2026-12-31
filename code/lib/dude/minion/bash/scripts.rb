require_relative '../../local/gate/quotes'

module Dude
  class Minion
    module Bash
      class Scripts
        Quotes = Local::Gate::Quotes
        PART = Quotes::PART
        QUOTED = /\A["']/
        RUNNER = /\b(?:ba|z|da|k)?sh\s+(?:\S+\s+)*-\w*c\w*\s+\z|\beval\s+\z/

        def self.of(command)
          parts = command.scan(PART).slice_after { it.match?(QUOTED) }
          parts.filter_map { body(it) }.join("\n")
        end

        def self.body(chunk)
          *outside, quote = chunk
          return unless quote.match?(QUOTED) && RUNNER.match?(outside.join)

          quote[1...-1]
        end
      end
    end
  end
end
