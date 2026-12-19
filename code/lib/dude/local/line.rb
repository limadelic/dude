require_relative 'asks'
require_relative 'block'
require_relative 'warnings'

module Dude
  module Local
    class Line
      COMPACT = 'compact'
      PROMPT = 'UserPromptSubmit'

      def initialize(input, claude)
        @input = input
        @claude = claude
        @block = Block.new(input, claude)
        @warnings = Warnings.new(input, claude)
      end

      def call
        return prompt if @input['hook_event_name'] == PROMPT
        return compact if @input['source'] == COMPACT

        [@block.call, @block.keys, *@warnings.call, @block.own_text]
          .compact.join("\n")
      end

      private

      def prompt
        "Your local: #{@block.path}" if @block.path
      end

      def compact
        [
          @block.call(fix: true), @block.keys, *@warnings.call,
          @block.own_text, Asks.new(@input, @claude).call
        ].compact.reject(&:empty?).join("\n")
      end
    end
  end
end
