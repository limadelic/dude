require_relative '../../grammar/sentence'
require_relative 'switch_command'
require_relative '../../../helpers/usage'

module Dude
  module Interface
    module Commands
      module Power
        class OnCommand
          Grammar = Interface::Grammar
          include Helpers::Usage
          include Grammar

          def self.shapes = [[]]

          def initialize(words, registry)
            @words = words
            @registry = registry
            @sentence = Sentence.new(words)
          end

          def call = switch.on

          private

          def switch
            SwitchCommand.new(@words, @registry)
          end
        end
      end
    end
  end
end
