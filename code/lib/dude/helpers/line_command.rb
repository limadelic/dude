require_relative '../local/resolver'
require_relative '../local/field'
require_relative '../sentence'
require_relative '../dudes/parentage'
require_relative 'selection'

module Dude
  module Helpers
    class LineCommand
      SHAPES = [[]]

      def initialize(words, registry)
        @words = words
        @registry = registry
        @named = Dude::Sentence.new(words).terms.any?(&:name)
      end

      def call
        owners.filter_map { |owner| line(owner) }.each { |text| puts text }
      end

      private

      def owners
        names.map { |name| parentage.origin(name) }.uniq
      end

      def names
        dudes = Selection.new(@words, @registry).dude_names
        return dudes if @named

        dudes.select { |name| parentage.origin(name) == name }
      end

      def parentage = Dude::Dudes::Parentage.new(@registry.roster)

      def line(owner)
        path = Dude::Local::Resolver.path_of(owner)
        text = Dude::Local::Field.new(path, self.class::KEY).text
        return unless text && kind?(owner)

        "#{owner}  #{text}"
      end

      def kind?(owner) = self.class::KINDS.include?(parentage.kind(owner))
    end
  end
end
