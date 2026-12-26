require_relative '../../sentence'
require_relative '../../dudes/report'

module Dude
  module Helpers
    module Views
      class CheckView
        def initialize(words, registry)
          @words = words
          @registry = registry
        end

        def call
          report = Dude::Dudes::Report.new(name, @registry.roster)
          puts report.call
          exit 1 unless report.ok?
        end

        private

        def name = Dude::Sentence.new(@words).terms.first.name
      end
    end
  end
end
