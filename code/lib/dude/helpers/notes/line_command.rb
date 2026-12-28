require_relative '../../local/resolver'
require_relative '../../local/field'
require_relative '../../grammar/sentence'
require_relative '../../dudes/parentage'
require_relative '../selection'
require_relative '../../terminal'

module Dude
  module Helpers
    module Notes
      class LineCommand
        SHAPES = [[]]

        def initialize(words, registry)
          @words = words
          @registry = registry
          @named = Dude::Grammar::Sentence.new(words).terms.any?(&:name)
        end

        def call
          lines = owners.filter_map { |owner| line(owner) }
          lines.each { |text| Terminal.puts text }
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

        def parentage = @registry.parentage

        def line(owner)
          text = Dude::Local::Field.new(path_of(owner), self.class::KEY).text
          return unless text && kind?(owner)

          "#{owner}  #{text}"
        end

        def path_of(owner)
          return Dude::Local::Resolver.path_of(owner) if names.include?(owner)

          Dude::Local::Resolver.parent_path(owner)
        end

        def kind?(owner) = self.class::KINDS.include?(parentage.kind(owner))
      end
    end
  end
end
