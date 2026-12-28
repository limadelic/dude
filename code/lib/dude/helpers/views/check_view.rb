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
          report = Dude::Dudes::Checks::Report.new(name, @registry.roster)
          Terminal.puts report.call
          Terminal.exit 1 unless report.ok?
        end

        private

        def name = Dude::Grammar::Sentence.new(@words).terms.first.name
      end
    end
  end
end
