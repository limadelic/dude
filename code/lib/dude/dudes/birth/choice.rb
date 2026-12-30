require_relative '../../files'
require_relative '../home'
require_relative 'name_taken'
require_relative '../moves/aside'

module Dude
  module Dudes
    module Birth
      class Choice
        Aside = Dudes::Moves::Aside
        NameTaken = Birth::NameTaken
        DEFAULT = 'dude'

        def initialize(registry, rows, dom, folder, homes = Home)
          @registry = registry
          @rows = rows
          @dom = dom
          @folder = folder
          @homes = homes
        end

        def free
          return DEFAULT if free?(DEFAULT)

          (1..).lazy
            .map { |n| "#{DEFAULT}#{n}" }
            .find { |name| free?(name) }
        end

        def twin(name) = NameTaken.new(name, @registry, @rows).stored

        def taken?(n)
          return Aside.taken?(n, @registry, @rows, home_of(n)) if removed?(n)

          NameTaken.new(n, @registry, @rows).call ||
            Files.exist?(home_of(n).path)
        end

        private

        def free?(name) = !taken?(name) && !twin_taken?(name)

        def twin_taken?(name)
          other = twin(name)
          other && taken?(other)
        end

        def removed?(name) = @registry.removed.include?(name)

        def home_of(name) = @homes.new(@folder, @dom&.dig('name'), name)
      end
    end
  end
end
