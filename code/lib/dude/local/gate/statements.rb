module Dude
  module Local
    module Gate
      class Statements
        SPLIT = /\\.|"(?:\\.|[^"\\])*"|'[^']*'|[^'"\\]+|./m
        BREAK = /\{\}|\$\{[^{}()`]*\}|\$\(|[`(){}]/
        QUOTED_BREAK = /\$\{[^{}()`]*\}|\$\(|`/
        SUBSTITUTION = /\$\(([^()`]*)\)/
        MARK = "\0"

        def initialize(command)
          @command = command
        end

        def call
          @command.gsub(SPLIT) { |part| breaks(part) }.split(MARK)
        end

        private

        def breaks(part)
          return part if part.start_with?("'")
          return part.gsub(BREAK) { |hit| keep(hit) } unless
            part.start_with?('"')

          part.gsub(SUBSTITUTION) { "#{MARK}#{Regexp.last_match(1)}#{MARK}" }
            .gsub(QUOTED_BREAK) { |hit| keep(hit) }
        end

        def keep(hit)
          hit.start_with?('${', '{}') ? hit : MARK
        end
      end
    end
  end
end
