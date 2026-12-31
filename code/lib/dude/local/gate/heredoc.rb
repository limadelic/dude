module Dude
  module Local
    module Gate
      class Heredoc
        START = /(?<!<)<<(-?)(['"]?)(\w+)\2/
        SUBSTITUTION = /\$\(([^()`]*)\)|`([^`]*)`/
        SHELL = /\b(?:bash|sh|zsh)\b/
        DATA = /\A\s*cat\b/
        Doc = Struct.new(:word, :dash, :mode)

        def initialize(command)
          @command = command
        end

        def call
          doc = nil
          @command.each_line.flat_map do |line|
            doc, out = doc ? step(doc, line) : start(line)
            out
          end.join
        end

        private

        def start(line)
          match = START.match(line)
          return [nil, [line]] unless match

          [Doc.new(match[3], match[1] == '-', mode(line, match[2])), [line]]
        end

        def step(doc, line)
          [(doc unless ends?(doc, line)), body(doc, line)]
        end

        def mode(line, quote)
          return :shell if SHELL.match?(line) || !DATA.match?(line)

          quote.empty? ? :expand : :literal
        end

        def ends?(doc, line)
          (doc.dash ? line.lstrip : line).chomp == doc.word
        end

        def body(doc, line)
          case doc.mode
          when :shell then [line]
          when :expand then substitutions(line)
          else []
          end
        end

        def substitutions(line)
          line.scan(SUBSTITUTION).map { |pair| "#{pair.compact.first}\n" }
        end
      end
    end
  end
end
