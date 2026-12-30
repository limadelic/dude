require_relative '../../../terminal'
require_relative '../../grammar/sentence'
require_relative '../../../claude/agents'
require_relative '../../../dudes/dom/store'
require_relative '../../../dudes/lists/list'
require_relative '../../../helpers/usage'

module Dude
  module Interface
    module Commands
      module Views
        class DonsView
          Grammar = Interface::Grammar
          include Helpers::Usage
          include Grammar
          DudeList = Dudes::Lists::List
          Agents = Claude::Agents
          Store = Dudes::Dom::Store

          def initialize(words, registry)
            @words = words
            @registry = registry
          end

          def call
            return usage unless minus_forks?

            Terminal.puts list.dons(minus: options.map { { forks: true } })
          end

          private

          def minus_forks?
            options.all? { |term| term.minus? && term.kind == 'forks' }
          end

          def options
            Sentence.new(@words).terms.reject do |term|
              term.kind == 'dons'
            end
          end

          def list
            DudeList.new(Agents.new, Store.new(@registry), @registry)
          end
        end
      end
    end
  end
end
