require_relative '../../terminal'
require_relative '../../grammar/sentence'
require_relative '../../dom/list'
require_relative '../../dom/selection'
require_relative '../../dom/store'
require_relative '../../dudes/lists/list'
require_relative '../usage'

module Dude
  module Helpers
    module Views
      class DomsCommand
        include Usage
        include Grammar
        include Dom
        DudeList = Dudes::Lists::List

        DomSelection = Dom::Selection

        DOM_WORDS = %w[forks fork dom]

        def initialize(words, registry)
          @registry = registry
          @sentence = Sentence.new(words)
        end

        def call
          return usage unless @sentence.command == 'list' && dom_terms?

          text = dom_list.call
          Terminal.puts text unless text.empty?
        end

        private

        def dom_list
          store = Store.new(@registry)
          dom_names.each { |name| store.verify!(name) }
          List.new(store, DudeList.new, selection)
        end

        def selection = DomSelection.new(@sentence.terms)

        def dom_names
          @sentence.terms.select { |term| term.kind == 'dom' }.map(&:name)
        end

        def dom_terms?
          @sentence.terms.all? { |term| dom_term?(term) }
        end

        def dom_term?(term)
          return !term.minus? if term.kind == 'doms'

          DOM_WORDS.include?(term.kind) || term.kind.include?('*')
        end
      end
    end
  end
end
