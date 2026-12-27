require 'io/wait'

module Dude
  module Display
    class Bar
      class Input
        WAIT = 1

        def initialize(io = $stdin)
          @io = io
        end

        def read
          return '' if @io.tty?
          return '' unless @io.wait_readable(WAIT)

          @io.read
        end
      end
    end
  end
end
