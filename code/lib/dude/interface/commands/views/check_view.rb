require_relative '../../../terminal'
require_relative '../../grammar/sentence'
require_relative '../../../local/checks/report'

module Dude
  module Interface
    module Commands
      module Views
        class CheckView
          Grammar = Interface::Grammar
          include Grammar
          Report = Local::Checks::Report

          def initialize(words, registry)
            @words = words
            @registry = registry
          end

          def call
            report = Report.new(name, @registry.roster)
            Terminal.puts report.call
            Terminal.exit 1 unless report.ok?
          end

          private

          def name = Sentence.new(@words).terms.first.name
        end
      end
    end
  end
end
