module Dude
  module Local
    class Statements
      SPLIT = /\\.|"(?:\\.|[^"\\])*"|'[^']*'|[^'"\\]+|./m
      BREAK = /\$\{[^{}]*\}|\$\(|<\(|>\(|[`(){}]/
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

        part.gsub(BREAK) { |hit| hit.start_with?('${') ? hit : MARK }
      end
    end
  end
end
