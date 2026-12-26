require_relative 'place'

module Dude
  module Dudes
    module Forks
      class Steps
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
          Place.new(id, @dude).call
        end
      end
    end
  end
end
