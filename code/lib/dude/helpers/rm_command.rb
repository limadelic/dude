require_relative '../everybody'
require_relative '../sentence'
require_relative 'list_command'
require_relative 'retire_command'
require_relative 'usage'

module Dude
  module Helpers
    class RmCommand
      include Usage

      SHAPES = [[:numbers]]

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
        @lists = ListCommand.new(words, registry)
      end

      def call
        return too_wide if Dude::Everybody.new(@sentence.terms).call

        act
      end

      private

      def act
        return RetireCommand.new(@words, @registry).remove if retiring?
        return needs_name('rm') if @sentence.terms.empty?
        return usage unless @lists.listed?
        return @lists.off if @sentence.words.empty?

        @lists.rm(@sentence.words.map(&:to_i))
      end

      def retiring?
        !@lists.listed? && @sentence.words.empty? && @sentence.terms.any?
      end
    end
  end
end
