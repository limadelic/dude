require_relative '../../grammar/sentence'
require_relative 'restore'
require_relative '../usage'

module Dude
  module Helpers
    module Power
      class RestoreCommand
        include Usage
        include Grammar

        def self.shapes = [[]]

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Sentence.new(words)
        end

        def call
          needs_one(@sentence.terms)
          Restore.new(@words, @registry).call
        end
      end
    end
  end
end
