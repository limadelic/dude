require_relative '../../../terminal'
require_relative '../../../dudes/dom/jobs/sort'
require_relative '../../grammar/sentence'
require_relative '../../target/targets'
require_relative '../usage'

module Dude
  module Interface
    module Commands
      module Acts
        class SortCommand
          Grammar = Interface::Grammar
          include Usage
          include Grammar
          Targets = Interface::Target::Targets
          Sort = Dudes::Dom::Jobs::Sort

          def self.shapes = [[]]

          def initialize(words, registry)
            @words = words
            @registry = registry
            @sentence = Sentence.new(words)
          end

          def call
            return usage if @sentence.terms.empty?

            doms.each { |dom| sort(dom) }
          end

          private

          def sort(dom)
            Sort.new(dom).call
            Terminal.puts "sorted: #{dom}"
          end

          def doms
            Targets.new(@words, @registry).call.map(&:dom).compact.uniq
          end
        end
      end
    end
  end
end
