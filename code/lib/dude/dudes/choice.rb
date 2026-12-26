require_relative '../grammar/name'
require_relative 'home'
require_relative 'birth/name_taken'
require_relative 'aside'

module Dude
  module Dudes
    class Choice
      def initialize(registry, rows, dom, folder)
        @registry = registry
        @rows = rows
        @dom = dom
        @folder = folder
      end

      def free
        return Grammar::Name::DEFAULT if free?(Grammar::Name::DEFAULT)

        (1..).lazy
          .map { |n| "#{Grammar::Name::DEFAULT}#{n}" }
          .find { |name| free?(name) }
      end

      def twin(name) = Birth::NameTaken.new(name, @registry, @rows).stored

      def taken?(n)
        return Aside.taken?(n, @registry, @rows, home_of(n)) if removed?(n)

        Birth::NameTaken.new(n, @registry, @rows).call ||
          File.exist?(home_of(n).path)
      end

      private

      def free?(name) = !taken?(name) && !twin_taken?(name)

      def twin_taken?(name)
        other = twin(name)
        other && taken?(other)
      end

      def removed?(name) = @registry.removed.include?(name)

      def home_of(name) = Home.new(@folder, @dom&.dig('name'), name)
    end
  end
end
