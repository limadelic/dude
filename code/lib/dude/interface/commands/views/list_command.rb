require_relative '../../../terminal'
require_relative '../../../filters'
require_relative '../../grammar/sentence'
require_relative 'list_rows'

module Dude
  module Interface
    module Commands
      module Views
        class ListCommand
          Grammar = Interface::Grammar
          include Grammar
          SETS = Filters::SETS

          def initialize(words, registry)
            @words = words
            @registry = registry
            @sources = Filters.sources
            @terms = Sentence.new(words).terms
            @kind = list_kind
          end

          def listed?
            !@kind.nil?
          end

          def list
            Terminal.puts source.call(narrowed)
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
            SETS.key?(kind) && @sources[kind].respond_to?(:clear)
          end

          def source = @sources[@kind]

          def narrowed
            ListRows.new(@words, @registry, @sources, @kind).call
          end

          def clear(found, numbers)
            Terminal.exit 1 unless source.clear(found, numbers)
          end
        end
      end
    end
  end
end
