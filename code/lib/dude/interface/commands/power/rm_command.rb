require_relative '../../grammar/sentence'
require_relative '../views/list_command'
require_relative 'retire_command'
require_relative '../../../helpers/usage'

module Dude
  module Interface
    module Commands
      module Power
        class RmCommand
          Grammar = Interface::Grammar
          include Helpers::Usage
          include Grammar
          ListCommand = Views::ListCommand

          def self.shapes = [[:numbers]]
          NUMBER = ->(word) { Integer(word, exception: false) || word }

          def initialize(words, registry)
            @words = words
            @registry = registry
            @sentence = Sentence.new(words)
            @lists = ListCommand.new(words, registry)
          end

          def call
            needs_one(@sentence.terms)
            act
          end

          private

          def act
            return RetireCommand.new(@words, @registry).remove if retiring?
            return needs_name('rm') if @sentence.terms.empty?
            return usage unless @lists.listed?
            return @lists.off if @sentence.words.empty?

            @lists.rm(@sentence.words.map(&NUMBER))
          end

          def retiring?
            !@lists.listed? && @sentence.words.empty? && @sentence.terms.any?
          end
        end
      end
    end
  end
end
