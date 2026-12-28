require 'io/wait'
require_relative '../terminal'

module Dude
  class Bar
    def self.input(...) = Input.new(...)

    class Input
      WAIT = 1

      def initialize(wait = WAIT)
        @io = Terminal.input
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
