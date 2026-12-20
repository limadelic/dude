require_relative '../sentence'
require_relative '../silo/paint'
require_relative 'selection'
require_relative 'targets'

module Dude
  module Helpers
    class ColorCommand
      def initialize(words, registry)
        @words = words
        @registry = registry
        @color = Dude::Sentence.new(words).words.first
      end

      def call
        silos = Targets.new(@words, @registry).call
        failed = silos.reject { |silo| paint(silo) }
        Selection.new(@words, @registry).call
        exit 1 if failed.any?
      end

      private

      def paint(silo)
        return true if Dude::Silo::Paint.new(silo.id, @color).call

        puts "failed: no session: #{silo.name}"
        false
      end
    end
  end
end
