require_relative '../sentence'
require_relative '../silo/eli_check'
require_relative 'eli_native'
require_relative 'selection'
require_relative 'usage'

module Dude
  module Helpers
    class EliCommand
      include Usage

      SHAPES = [['global'], ['pr'], []]

      def initialize(words, registry)
        @words = words
        @registry = registry
      end

      def call
        return lint if sentence.words.empty?
        return usage unless native?

        exit EliNative.new(sentence.words.first).call
      end

      private

      def sentence = @sentence ||= Dude::Sentence.new(@words)

      def native?
        sentence.filters.empty? && EliNative.word?(sentence.words.first)
      end

      def lint
        blocks = Selection.new(@words, @registry).blocks
        check = Dude::Silo::EliCheck.new(blocks, @registry.roster)
        puts check.lines
        exit 1 if check.failed?
      end
    end
  end
end
