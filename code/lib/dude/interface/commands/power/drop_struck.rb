require_relative '../../grammar/sentence'
require_relative '../../../dudes/lists/known'
require_relative '../../target/selector'
require_relative '../../../dudes/roster/struck'

module Dude
  module Interface
    module Commands
      module Power
        class DropStruck
          Grammar = Interface::Grammar
          include Grammar
          include Dudes::Lists
          Struck = Dudes::Roster::Struck
          Selector = Interface::Target::Selector

          def initialize(words, registry)
            @registry = registry
            @sentence = Sentence.new(words)
            @names = Selector.new(@sentence.terms).dudes
          end

          def call
            return unless only_struck?

            @names.each { |name| Struck.new(@registry).drop(name) }
            @names
          end

          private

          def only_struck?
            @names.any? && @names.size == @sentence.terms.size &&
              @sentence.words.empty? && (@names - hidden).empty?
          end

          def hidden = Known.new(@registry).hidden
        end
      end
    end
  end
end
