require_relative '../../minion'
require_relative '../../interface/grammar/sentence'

module Dude
  module Helpers
    module Entry
      class MinionSentence
        Grammar = Interface::Grammar
        include Grammar

        def self.shapes = [[:name], []]

        def initialize(words, _registry)
          @sentence = Sentence.new(words)
        end

        def call = Minion.new(name).run

        private

        def name
          return @sentence.words.join(' ') if @sentence.words.any?

          @sentence.terms.first&.name
        end
      end
    end
  end
end
