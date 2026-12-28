require_relative '../../terminal'
require_relative '../../dom/jobs/sort'
require_relative '../../grammar/sentence'
require_relative '../target/targets'
require_relative '../usage'

module Dude
  module Helpers
    module Acts
      class SortCommand
        include Usage

        SHAPES = [[]]

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Dude::Grammar::Sentence.new(words)
        end

        def call
          return usage if @sentence.terms.empty?

          doms.each { |dom| sort(dom) }
        end

        private

        def sort(dom)
          Dude::Dom::Jobs::Sort.new(dom).call
          Terminal.puts "sorted: #{dom}"
        end

        def doms
          Target::Targets.new(@words, @registry).call.map(&:dom).compact.uniq
        end
      end
    end
  end
end
