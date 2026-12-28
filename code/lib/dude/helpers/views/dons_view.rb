require_relative '../../terminal'
require_relative '../../grammar/sentence'
require_relative '../../loops/agents'
require_relative '../../dom/store'
require_relative '../../dudes/lists/list'
require_relative '../usage'

module Dude
  module Helpers
    module Views
      class DonsView
        include Usage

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
          Grammar.sentence(@words).terms.reject do |term|
            term.kind == 'dons'
          end
        end

        def list
          Dudes.list(
            Loops.agents, Dom.store(@registry), @registry
          )
        end
      end
    end
  end
end
