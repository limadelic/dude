module Dude
  class Minion
    module Bash
      class Cards
        WORK = /\bgh\s+((-R|--repo)\s+\S+\s+)?(issue|project)\s+[\w-]/
        TOOLS = %w[Bash Agent].freeze

        def initialize(owner, name, data)
          @owner = owner
          @name = name
          @data = data
        end

        def reason
          return unless @owner && work?
          return if mine?

          "cards are for @#{@owner}, send it to them"
        end

        private

        def work? = TOOLS.include?(@data['tool_name']) && WORK.match?(text)

        def mine? = @name == @owner || @name.start_with?("#{@owner} ⑂ ")

        def text
          input = @data['tool_input']
          return '' unless input.is_a?(Hash)

          input.values_at('command', 'prompt').join(' ')
        end
      end
    end
  end
end
