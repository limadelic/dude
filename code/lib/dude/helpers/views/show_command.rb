require_relative '../../filters'
require_relative '../../grammar/sentence'
require_relative '../../dudes/lists/list'
require_relative 'list_command'
require_relative '../selection'

module Dude
  module Helpers
    module Views
      class ShowCommand
        SHAPES = []

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Dude::Grammar::Sentence.new(words)
          @lists = ListCommand.new(words, registry)
        end

        def call
          return view.new(@words, @registry).call if view?
          return @lists.list if @lists.listed?

          Selection.new(
            @words, @registry, renderer: Dude::Dudes::Lists::List
          ).call
        end

        private

        def view?
          view_term && Filters::VIEWS.key?(view_term.kind)
        end

        def view = Filters::VIEWS[view_term.kind]

        def view_term = @sentence.list_term || single

        def single
          terms = @sentence.terms
          terms.first if terms.one? && !terms.first.minus?
        end
      end
    end
  end
end
