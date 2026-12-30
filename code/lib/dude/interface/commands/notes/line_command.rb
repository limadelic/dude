require_relative '../../../local/resolver'
require_relative '../../../dudes/talk/field'
require_relative '../../grammar/sentence'
require_relative '../../../dudes/parentage'
require_relative '../../target/selection'
require_relative '../../../terminal'

module Dude
  module Interface
    module Commands
      module Notes
        class LineCommand
          Grammar = Interface::Grammar
          Selection = Interface::Target::Selection
          Field = Dudes::Talk::Field
          include Grammar
          include Local

          def self.shapes = [[]]

          def initialize(words, registry)
            @words = words
            @registry = registry
            @named = Sentence.new(words).terms.any?(&:name)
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
            text = Field.new(path_of(owner), key).text
            return unless text && kind?(owner)

            "#{owner}  #{text}"
          end

          def path_of(owner)
            return Resolver.path_of(owner) if names.include?(owner)

            Resolver.parent_path(owner)
          end

          def kind?(owner) = kinds.include?(parentage.kind(owner))
        end
      end
    end
  end
end
