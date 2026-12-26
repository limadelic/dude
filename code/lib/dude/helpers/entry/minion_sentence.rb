require_relative '../../minion'
require_relative '../../sentence'

module Dude
  module Helpers
    module Entry
      class MinionSentence
        SHAPES = [[:name], []]

        def initialize(words, _registry)
          @sentence = Dude::Sentence.new(words)
        end

        def call = Dude::Minion.new(name).run

        private

        def name
          return @sentence.words.join(' ') if @sentence.words.any?

          @sentence.terms.first&.name
        end
      end
    end
  end
end
