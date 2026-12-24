require_relative '../sentence'
require_relative 'list_command'
require_relative 'switch_command'
require_relative 'usage'

module Dude
  module Helpers
    class OffCommand
      include Usage

      SHAPES = [[]]

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
        @lists = ListCommand.new(words, registry)
      end

      def call
        return @lists.off if @lists.listed?
        return usage if @words[-2] == 'color'

        switch.off
      end

      private

      def switch
        return needs_name('off') if @sentence.terms.empty?

        SwitchCommand.new(@words, @registry)
      end
    end
  end
end
