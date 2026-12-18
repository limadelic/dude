require_relative 'asks'
require_relative 'block'
require_relative 'warnings'

module Dude
  module Local
    class Line
      COMPACT = 'compact'

      def initialize(input, claude)
        @input = input
        @claude = claude
        @block = Block.new(input, claude)
        @warnings = Warnings.new(input, claude)
      end

      def call
        return compact if @input['source'] == COMPACT

        [@block.call, @block.keys, *@warnings.call, @block.own_text]
          .compact.join("\n")
      end

      private

      def compact
        [
          @block.call, @block.keys, *@warnings.call, @block.own_text,
          Asks.new(@input, @claude).call
        ].compact.reject(&:empty?).join("\n")
      end
    end
  end
end
