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

          def initialize(words, registry)
            @words = words
            @registry = registry
          end

          def call
            return lint if sentence.words.empty?
            return usage unless native?
            return local if sentence.words.first == 'local'

            exit Native.new(sentence.words.first).call
          end

          private

          def sentence = @sentence ||= Dude::Grammar::Sentence.new(@words)

          def native?
            sentence.filters.empty?
          end

          def lint
            blocks = Selection.new(@words, @registry).blocks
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
