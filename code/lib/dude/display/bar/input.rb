require 'io/wait'

module Dude
  module Display
    class Bar
      class Input
        WAIT = 1

        def initialize(io = $stdin, wait = WAIT)
          @io = io
          @wait = wait
        end

        def read
          return '' if @io.tty?
          return '' unless @io.wait_readable(@wait)

          @io.read
        end
      end
    end
  end
end
