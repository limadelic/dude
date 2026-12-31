module Dude
  module Local
    module Gate
      class Heredoc
        START = /(?<!<)<<(-?)(['"]?)(\w+)\2/
        SUBSTITUTION = /\$\(([^()`]*)\)|`([^`]*)`/
        SEPARATOR = /;|&&|\|\||\||\(/
        SHELLS = %w[bash sh zsh ssh]
        Doc = Struct.new(:word, :dash, :mode)

        def initialize(command)
          @command = command
          @lines = command.each_line.to_a
        end

        def call
          doc = nil
          @lines.each_with_index.flat_map do |line, index|
            doc, out = doc ? step(doc, line) : start(line, index)
            out
          end.join
        end

        private

        def start(line, index)
          match = START.match(line)
          return [nil, [line]] unless match

          doc = Doc.new(match[3], match[1] == '-', mode(line, match))
          return [nil, [line]] unless closed?(doc, index)

          [doc, [line]]
        end

        def closed?(doc, index)
          @lines.drop(index + 1).any? { ends?(doc, it) }
        end

        def step(doc, line)
          [(doc unless ends?(doc, line)), body(doc, line)]
        end

        def mode(line, match)
          return :shell if shell?(line, match)

          match[2].empty? ? :expand : :literal
        end

        def shell?(line, match)
          head = line[0...match.begin(0)].split(SEPARATOR, -1).last.to_s
          shells?(head) || shells?(line[match.end(0)..])
        end

        def shells?(text)
          text.split(/[\s;&|()]+/).any? { SHELLS.include?(File.basename(it)) }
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
