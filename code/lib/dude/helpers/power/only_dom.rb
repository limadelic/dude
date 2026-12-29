require_relative '../../dom/retirement'
require_relative '../../grammar/sentence'

module Dude
  module Helpers
    module Power
      class OnlyDom
        include Grammar

        def initialize(words)
          @words = words
        end

        def name
          term = single_term
          term.name if term&.kind == 'dom'
        end

        def row(registry)
          Dom.retirement(name, registry) if name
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
