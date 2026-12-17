require_relative 'block'
require_relative 'warnings'

module Dude
  module Local
    class Line
      def initialize(input, claude)
        @block = Block.new(input, claude)
        @warnings = Warnings.new(input, claude)
      end

      def call
        [@block.call, *@warnings.call, @block.own_text].compact.join("\n")
      end
    end
  end
end
