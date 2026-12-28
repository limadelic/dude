require_relative '../../grammar/sentence'
require_relative '../views/list_command'
require_relative 'switch_command'
require_relative '../usage'

module Dude
  module Helpers
    module Power
      class OffCommand
        include Usage

        def self.shapes = [[]]

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Grammar.sentence(words)
          @lists = Views.list_command(words, registry)
        end

        def call
          return @lists.off if @lists.listed?
          return usage if @words[-2] == 'color'

          switch.off
        end

        private

        def switch = SwitchCommand.new(@words, @registry)
      end
    end
  end
end
