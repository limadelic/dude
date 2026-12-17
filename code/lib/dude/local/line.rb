require_relative 'block'

module Dude
  module Local
    class Line
      def initialize(input, claude)
        @block = Block.new(input, claude)
      end

      def call
        [@block.call, @block.own_text].compact.join("\n")
      end
    end
  end
end
