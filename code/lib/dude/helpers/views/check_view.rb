require_relative '../../terminal'
require_relative '../../grammar/sentence'
require_relative '../../dudes/checks/report'

module Dude
  module Helpers
    module Views
      class CheckView
        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def call
          report = Dudes.report(name, @registry.roster)
          Terminal.puts report.call
          Terminal.exit 1 unless report.ok?
        end

        private

        def name = Grammar.sentence(@words).terms.first.name
      end
    end
  end
end
