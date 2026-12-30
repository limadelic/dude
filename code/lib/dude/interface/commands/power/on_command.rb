require_relative '../../grammar/sentence'
require_relative 'switch_command'
require_relative '../usage'

module Dude
  module Interface
    module Commands
      module Power
        class OnCommand
          Grammar = Interface::Grammar
          include Interface::Commands::Usage
          include Grammar

          def self.shapes = [[]]

          def initialize(words, registry)
            @words = words
            @registry = registry
            @sentence = Sentence.new(words)
          end

          def call = SwitchCommand.new(@words, @registry).on
        end
      end
    end
  end
end
