module Dude
  module Local
    module Gate
      class Heredoc
        START = /(?<!<)<<(-?)(['"]?)(\w+)\2/
        SUBSTITUTION = /\$\(([^()`]*)\)|`([^`]*)`/
        SEPARATOR = /;|&&|\|\||\||(?<!\$)\(/
        SHELLS = %w[bash sh zsh dash ksh ssh eval source .]
        INTERPRETERS = %w[ruby node perl python python3]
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
          @lines.drop(index + 1).any? { ends?(doc, _1) }
        end

        def step(doc, line)
          [(doc unless ends?(doc, line)), body(doc, line)]
        end

        def mode(line, match)
          return :shell if named?(line, match, SHELLS)
          return :run if named?(line, match, INTERPRETERS)

          match[2].empty? ? :expand : :literal
        end

        def named?(line, match, list)
          head = line[0...match.begin(0)].split(SEPARATOR, -1).last.to_s
          listed?(head, list) || listed?(line[match.end(0)..], list)
        end

        def listed?(text, list)
          text.split(/[\s;&|()]+/).any? { list.include?(File.basename(_1)) }
        end

        def ends?(doc, line)
          (doc.dash ? line.lstrip : line).chomp == doc.word
        end

        def body(doc, line)
          return [line] if doc.mode == :shell
          return [code(line)] if doc.mode == :run

          doc.mode == :expand ? substitutions(line) : []
        end

        def code(line)
          "-e \"#{line.chomp.gsub(/["\\$`]/) { "\\#{_1}" }}\"\n"
        end

        def substitutions(line)
          line.scan(SUBSTITUTION).map { |pair| "#{pair.compact.first}\n" }
        end
      end
    end
  end
end
