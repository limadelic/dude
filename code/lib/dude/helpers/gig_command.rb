require_relative 'line_command'

module Dude
  module Helpers
    class GigCommand < LineCommand
      KEY = 'gig'
      KINDS = %w[solo]
    end
  end
end
