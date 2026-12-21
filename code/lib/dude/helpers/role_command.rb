require_relative '../local/resolver'
require_relative '../local/role'
require_relative '../sentence'
require_relative '../silo/parentage'
require_relative 'selection'

module Dude
  module Helpers
    class RoleCommand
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
        text = Dude::Local::Role.new(path_of(owner)).text
        return unless text && %w[idol core].include?(parentage.kind(owner))

        "#{owner}  #{text}"
      end

      def path_of(owner)
        input = { 'name' => owner }
        Dude::Local::Resolver.new(input, "#{Dir.home}/.claude").path
      end
    end
  end
end
