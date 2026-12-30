require_relative '../../../terminal'
require_relative '../../../dudes/dom/store'
require_relative '../../grammar/sentence'
require_relative '../../../dudes/lists/list'

module Dude
  module Interface
    module Commands
      module Views
        class DonView
          Grammar = Interface::Grammar
          include Grammar
          DudeList = Dudes::Lists::List
          Store = Dudes::Dom::Store

          def initialize(words, registry)
            @words = words
            @registry = registry
          end

          def call
            Store.new(@registry).verify!(name)
            Terminal.puts DudeList.new.dons(name)
          end

          private

          def name = Sentence.new(@words).terms.first.name
        end
      end
    end
  end
end
