require_relative '../dom/sort'
require_relative '../sentence'
require_relative 'targets'
require_relative 'usage'

module Dude
  module Helpers
    class SortCommand
      include Usage

      SHAPES = [[]]

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
      end

      def call
        return usage if @sentence.terms.empty?

        doms.each { |dom| Dude::Dom::Sort.new(dom).call }
      end

      private

      def doms
        Targets.new(@words, @registry).call.map(&:dom).compact.uniq
      end
    end
  end
end
