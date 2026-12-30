require_relative '../../grammar/sentence'
require_relative 'restore'
require_relative '../usage'

module Dude
  module Interface
    module Commands
      module Power
        class RestoreCommand
          Grammar = Interface::Grammar
          include Interface::Commands::Usage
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
end
