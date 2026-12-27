require_relative '../../../filters'
require_relative '../../../grammar/sentence'
require_relative '../../../dudes/checks/eli_check'
require_relative 'native'
require_relative 'local'
require_relative '../../selection'
require_relative '../../usage'

module Dude
  module Helpers
    module Notes
      module Eli
        class Command
          include Usage

          SHAPES = [['global'], ['pr'], ['local'], []]
          TAIL = { 'local' => [:name] }
          NAMED_KINDS = [Filters::NAMED, 'dom']

          def initialize(words, registry)
            @words = words
            @registry = registry
          end

          def call
            return lint(lint_words) if lint?
            return usage unless native?
            return local if sentence.words.first == 'local'

            exit Native.new(sentence.words.first).call
          end

          private

          def sentence = @sentence ||= Dude::Grammar::Sentence.new(@words)

          def native?
            sentence.filters.empty?
          end

          def lint? = sentence.words.empty? || named_local? || tail_local?

          def lint_words
            return [Filters::NAMED, sentence.words.last] if tail_local?

            @words
          end

          def named_local?
            sentence.words == ['local'] && sentence.filters.any? &&
              sentence.terms.all? { |term| NAMED_KINDS.include?(term.kind) }
          end

          def tail_local?
            sentence.filters.empty? && sentence.words.size == 2 &&
              sentence.words.first == 'local'
          end

          def lint(words)
            blocks = Selection.new(words, @registry).blocks
            check = Dude::Dudes::Checks::EliCheck.new(blocks, @registry.roster)
            puts check.lines
            exit 1 if check.failed?
          end

          def local
            exit Local.new(@registry).call
          end
        end
      end
    end
  end
end
