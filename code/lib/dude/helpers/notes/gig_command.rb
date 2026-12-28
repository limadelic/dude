require_relative 'line_command'

module Dude
  module Helpers
    module Notes
      class GigCommand < LineCommand
        def key = 'gig'
        def kinds = %w[solo]
      end
    end
  end
end
