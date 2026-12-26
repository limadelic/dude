module Dude
  module Dudes
    module Forks
      class Steps
        def initialize(look, row, local, session)
          @look = look
          @row = row
          @local = local
          @session = session
        end

        def call
          @row.hold
          @local.make
          id = @session.start
          finish(id)
        end

        private

        def finish(id)
          @row.seat(id)
          @session.wait(id)
          @look.call(id)
        end
      end
    end
  end
end
