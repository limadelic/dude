require_relative '../local/resolver'
require_relative '../local/field'
require_relative '../sentence'
require_relative '../silo/parentage'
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
        silos = Selection.new(@words, @registry).silo_names
        return silos if @named

        silos.select { |name| parentage.origin(name) == name }
      end

      def parentage = Dude::Silo::Parentage.new(@registry.roster)

      def line(owner)
        text = Dude::Local::Field.new(path_of(owner), self.class::KEY).text
        return unless text && kind?(owner)

        "#{owner}  #{text}"
      end

      def kind?(owner) = self.class::KINDS.include?(parentage.kind(owner))

      def path_of(owner)
        input = { 'name' => owner }
        Dude::Local::Resolver.new(input, "#{Dir.home}/.claude").path
      end
    end
  end
end
