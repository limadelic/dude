require_relative '../../dudes/lists/known'
require_relative '../../interface/grammar/sentence'
require_relative '../../interface/target/selection'

module Dude
  module Helpers
    module Views
      class ListRows
        Grammar = Interface::Grammar
        Selection = Interface::Target::Selection
        include Grammar
        Known = Dudes::Lists::Known

        def initialize(words, registry, sources, kind)
          @words = words
          @registry = registry
          @sources = sources
          @kind = kind
          @terms = Sentence.new(words).terms
        end

        def call
          rows = @terms.one? ? source.rows : picked
          gone = Known.new(@registry).hidden
          rows.reject { |row| gone.include?(row.first) }
        end

        private

        def source = @sources[@kind]

        def picked
          names = set_names
          source.rows.select { |row| names.include?(row.first) }
        end

        def set_names
          Selection.new(@words, @registry, @sources).blocks
            .flat_map { |_header, pairs| pairs.map(&:first) }
        end
      end
    end
  end
end
