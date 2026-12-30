require_relative '../../../dudes/dom/store'
require_relative '../../../dudes/dom/selection'
require_relative '../../grammar/sentence'
require_relative '../../../refusal'
require_relative '../../target/selection'

module Dude
  module Interface
    module Commands
      module Power
        class DomsSwitch
          Store = Dudes::Dom::Store
          DomSelection = Dudes::Dom::Selection
          DudeSelection = Interface::Target::Selection

          def self.for?(sentence)
            kinds = sentence.terms.map(&:kind)
            %w[on off].include?(sentence.command) && kinds.include?('doms') &&
              kinds.all? { _1 == 'doms' || _1.include?('*') } &&
              kinds.any? { _1.include?('*') }
          end

          def initialize(sentence, registry)
            @sentence = sentence
            @registry = registry
          end

          def names
            found = live_names.select { selection.keep?(_1) }
            raise Refusal, unmatched if found.empty?

            found
          end

          def dudes = names.flat_map { dom_dudes(_1) }.uniq

          private

          def dom_dudes(dom)
            DudeSelection.new(['dom', dom], @registry).all_names
          end

          def live_names
            Store.new(@registry).load.reject { _1['removed'] }
              .map { _1['name'] }
          end

          def selection = DomSelection.new(@sentence.terms)

          def pattern
            @sentence.terms.map(&:kind).reject { _1 == 'doms' }.join(' ')
          end

          def unmatched
            "No dom matches #{pattern}. Type dude doms to see the doms."
          end
        end
      end
    end
  end
end
