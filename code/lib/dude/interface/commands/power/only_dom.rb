require_relative '../../../dudes/dom/retirement'
require_relative '../../grammar/sentence'

module Dude
  module Interface
    module Commands
      module Power
        class OnlyDom
          Grammar = Interface::Grammar
          include Grammar
          Retirement = Dudes::Dom::Retirement

          def initialize(words)
            @words = words
          end

          def name
            term = single_term
            term.name if term&.kind == 'dom'
          end

          def row(registry)
            Retirement.new(name, registry) if name
          end

          private

          def single_term
            terms = Sentence.new(@words).terms
            terms.first if terms.one? && !terms.first.minus?
          end
        end
      end
    end
  end
end
