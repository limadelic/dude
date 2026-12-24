module Dude
  module Helpers
    class EliNative
      WORDS = %w[global pr].freeze

      def self.word?(word) = WORDS.include?(word)

      def initialize(word)
        @word = word
      end

      def call
        require 'eli'
        ::Eli::CLI.new([@word]).run
      end
    end
  end
end
