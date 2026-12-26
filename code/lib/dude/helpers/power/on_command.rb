require_relative '../../grammar/sentence'
require_relative 'switch_command'
require_relative '../usage'

module Dude
  module Helpers
    module Power
      class OnCommand
        include Usage

        SHAPES = [[]]

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Dude::Grammar::Sentence.new(words)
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
