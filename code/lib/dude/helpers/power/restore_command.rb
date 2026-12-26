require_relative '../../grammar/sentence'
require_relative 'restore'
require_relative '../usage'

module Dude
  module Helpers
    module Power
      class RestoreCommand
        include Usage

        SHAPES = [[]]

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Dude::Grammar::Sentence.new(words)
        end

        def call
          refuse_everybody(@sentence.terms)
          Restore.new(@words, @registry).call
        end
      end
    end
  end
end
