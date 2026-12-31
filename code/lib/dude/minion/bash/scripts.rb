require_relative '../../local/gate/heredoc'
require_relative '../../local/gate/quotes'

module Dude
  class Minion
    module Bash
      class Scripts
        Heredoc = Local::Gate::Heredoc
        Quotes = Local::Gate::Quotes
        PART = Quotes::PART
        QUOTED = /\A["']/
        START = /(?<![^\s;&|(`])(?:[^\s;&|]*\/)?/
        SHELL = /(?:ba|z|da|k)?sh[ \t]+(?:[^\s;&|]+[ \t]+)*-\w*c\w*/
        RUNNER = /#{START}(?:#{SHELL}|eval)[ \t]+\z/

        def self.of(command)
          text = Heredoc.new(command).call
          parts = text.scan(PART).slice_after { it.match?(QUOTED) }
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
