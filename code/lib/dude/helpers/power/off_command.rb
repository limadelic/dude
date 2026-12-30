require_relative '../../interface/grammar/sentence'
require_relative '../views/list_command'
require_relative 'switch_command'
require_relative '../usage'

module Dude
  module Helpers
    module Power
      class OffCommand
        Grammar = Interface::Grammar
        include Usage
        include Grammar
        ListCommand = Views::ListCommand

        def self.shapes = [[]]

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Sentence.new(words)
          @lists = ListCommand.new(words, registry)
        end

        def call
          return @lists.off if @lists.listed?
          return usage if @words[-2] == 'color'

          SwitchCommand.new(@words, @registry).off
        end
      end
    end
  end
end
