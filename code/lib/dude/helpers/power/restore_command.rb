require_relative '../../grammar/sentence'
require_relative 'retire_command'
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
          RetireCommand.new(@words, @registry).restore
        end
      end
    end
  end
end
