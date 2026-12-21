require_relative '../sentence'
require_relative '../silo/paint'
require_relative 'attempt'
require_relative 'selection'
require_relative 'targets'
require_relative 'usage'

module Dude
  module Helpers
    class ColorCommand
      include Usage

      SHAPES = [[Dude::Silo::Paint::COLOR]]

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
        @color = @sentence.words.first
      end

      def call
        return usage if @sentence.terms.empty?

        silos = Targets.new(@words, @registry).call
        failed = silos.reject { |silo| paint(silo) }
        Selection.new(@words, @registry).call
        exit 1 if failed.any?
      end

      private

      def paint(silo)
        return true if Dude::Silo::Paint.new(silo.id, @color).call

        Attempt.no_session(silo.name)
      end
    end
  end
end
