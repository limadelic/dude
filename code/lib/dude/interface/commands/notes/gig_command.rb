require_relative 'line_command'

module Dude
  module Interface
    module Commands
      module Notes
        class GigCommand < LineCommand
          def key = 'gig'
          def kinds = %w[solo]
        end
      end
    end
  end
end
