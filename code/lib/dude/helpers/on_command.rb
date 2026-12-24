require_relative '../sentence'
require_relative 'switch_command'
require_relative 'usage'

module Dude
  module Helpers
    class OnCommand
      include Usage

      SHAPES = [[]]

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
      end

      def call = switch.on

      private

      def switch
        return needs_name('on') if @sentence.terms.empty?

        SwitchCommand.new(@words, @registry)
      end
    end
  end
end
