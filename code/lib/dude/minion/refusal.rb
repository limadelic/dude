module Dude
  class Minion
    class Refusal
      SENT = %w[
        Bash Edit Write NotebookEdit Grep Glob WebSearch WebFetch
      ].freeze
      FREE = %w[SendMessage StructuredOutput].freeze
      SEND = 'send the minion'
      ASK = 'send the minion, and ask for only what you need'

      def initialize(tool)
        @tool = tool.to_s
      end

      def free? = FREE.include?(@tool)

      def reason
        return ASK if @tool == 'Read'

        SEND if SENT.include?(@tool) || @tool.start_with?('mcp__')
      end
    end
  end
end
