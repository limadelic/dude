require_relative '../sentence'
require_relative 'retire_command'
require_relative 'usage'

module Dude
  module Helpers
    class RestoreCommand
      include Usage

      SHAPES = [[]]

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
      end

      def call
        refuse_everybody(@sentence.terms)
        return needs_name('-rm') if @sentence.terms.empty?

        RetireCommand.new(@words, @registry).restore
      end
    end
  end
end
