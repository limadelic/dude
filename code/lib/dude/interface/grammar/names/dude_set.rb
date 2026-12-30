require_relative '../../commands'
require_relative '../sentence'
require_relative '../../../dudes/parentage'

module Dude
  module Interface
    module Grammar
      module Names
        class DudeSet
          LIST = Commands::LIST
          Parentage = Dudes::Parentage

          def initialize(registry)
            @registry = registry
          end

          def list?(group)
            sentence = Sentence.new(group)
            sentence.command == LIST &&
              sentence.terms.any? { |term| dude?(term) }
          end

          private

          def dude?(term)
            return false unless term.name

            parentage = Parentage.new(@registry.roster)
            @registry.roster.any? do |name, _row|
              [name, parentage.dom(name), name.split('.').first]
                .include?(term.name)
            end
          end
        end
      end
    end
  end
end
