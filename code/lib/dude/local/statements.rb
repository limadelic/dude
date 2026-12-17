module Dude
  module Local
    class Statements
      SPLIT = /\\.|"(?:\\.|[^"\\])*"|'[^']*'|[^'"\\]+|./m
      BREAK = /\$\{[^{}()`]*\}|\$\(|[`(){}]/
      QUOTED_BREAK = /\$\{[^{}()`]*\}|\$\(|`/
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

        pattern = part.start_with?('"') ? QUOTED_BREAK : BREAK
        part.gsub(pattern) { |hit| hit.start_with?('${') ? hit : MARK }
      end
    end
  end
end
