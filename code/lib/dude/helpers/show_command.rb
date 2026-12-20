require_relative '../filters'
require_relative '../sentence'
require_relative '../silo/list'
require_relative 'list_command'
require_relative 'selection'

module Dude
  module Helpers
    class ShowCommand
      SHAPES = []

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
        @lists = ListCommand.new(words, registry)
      end

      def call
        return @lists.list if @lists.listed?
        return Filters::VIEWS[single.kind].new(@words, @registry).call if view?

        Selection.new(@words, @registry, renderer: Dude::Silo::List).call
      end

      private

      def view?
        single && Filters::VIEWS.key?(single.kind)
      end

      def single
        terms = @sentence.terms
        terms.first if terms.one? && !terms.first.minus?
      end
    end
  end
end
