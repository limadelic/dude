require_relative 'fork_place'

module Dude
  module Dudes
    class ForkSteps
      def initialize(dude, row, local, session)
        @dude = dude
        @row = row
        @local = local
        @session = session
      end

      def call
        @row.add
        @local.make
        id = @session.start
        finish(id)
      end

      private

      def finish(id)
        @row.add(id)
        @session.wait(id)
        ForkPlace.new(id, @dude).call
      end
    end
  end
end
