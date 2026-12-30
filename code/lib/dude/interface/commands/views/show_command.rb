require_relative '../../../filters'
require_relative '../../grammar/sentence'
require_relative '../../../dudes/lists/list'
require_relative 'list_command'
require_relative '../../target/selection'

module Dude
  module Interface
    module Commands
      module Views
        class ShowCommand
          Grammar = Interface::Grammar
          Selection = Interface::Target::Selection
          include Grammar
          VIEWS = Filters::VIEWS
          DudeList = Dudes::Lists::List

          def self.shapes = []

          def initialize(words, registry)
            @words = words
            @registry = registry
            @sentence = Sentence.new(words)
            @lists = ListCommand.new(words, registry)
          end

          def call
            return view.new(@words, @registry).call if view?
            return @lists.list if @lists.listed?

            Selection.new(@words, @registry, renderer: DudeList).call
          end

          private

          def view?
            view_term && VIEWS.key?(view_term.kind)
          end

          def view = VIEWS[view_term.kind]

          def view_term = @sentence.list_term || single

          def single
            terms = @sentence.terms
            terms.first if terms.one? && !terms.first.minus?
          end
        end
      end
    end
  end
end
