require_relative '../../../terminal'
require_relative '../../filters'
require_relative '../../grammar/sentence'
require_relative '../../../local/caller_local'
require_relative 'list_rows'
require_relative 'own_rows'

module Dude
  module Interface
    module Commands
      module Views
        class ListCommand
          Grammar = Interface::Grammar
          include Grammar
          SETS = Filters::SETS
          CallerLocal = Local::CallerLocal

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
            rows = OwnRows.new(owner, found)
            numbers = rows.numbers
            rows.check(numbers)
            clear(found, numbers)
          end

          def rm(numbers)
            found = narrowed
            OwnRows.new(owner, found).check(numbers)
            clear(found, numbers)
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

          def owner
            CallerLocal.new(@registry).name if @kind == 'nags'
          end

          def clear(found, numbers)
            Terminal.exit 1 unless source.clear(found, numbers)
          end
        end
      end
    end
  end
end
