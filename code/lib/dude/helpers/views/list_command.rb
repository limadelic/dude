require_relative '../../dudes/lists/known'
require_relative '../../filters'
require_relative '../../grammar/sentence'
require_relative '../selection'

module Dude
  module Helpers
    module Views
      class ListCommand
        def initialize(words, registry)
          @words = words
          @registry = registry
          @sources = Filters.sources
          @terms = Dude::Grammar::Sentence.new(words).terms
          @kind = list_kind
        end

        def listed?
          !@kind.nil?
        end

        def list
          puts source.call(narrowed)
        end

        def off
          found = narrowed
          clear(found, (1..found.size).to_a)
        end

        def rm(numbers)
          clear(narrowed, numbers)
        end

        private

        def list_kind
          term = @terms.reverse.find do |found|
            !found.minus? && numbered?(found.kind)
          end
          term&.kind
        end

        def numbered?(kind)
          Filters::SETS.key?(kind) && @sources[kind].respond_to?(:clear)
        end

        def source = @sources[@kind]

        def narrowed
          rows = @terms.one? ? source.rows : picked
          gone = Dudes::Lists::Known.new(@registry).hidden
          rows.reject { |row| gone.include?(row.first) }
        end

        def picked
          names = set_names
          source.rows.select { |row| names.include?(row.first) }
        end

        def set_names
          Selection.new(@words, @registry, @sources).blocks
            .flat_map { |_header, pairs| pairs.map(&:first) }
        end

        def clear(found, numbers)
          exit 1 unless source.clear(found, numbers)
        end
      end
    end
  end
end
