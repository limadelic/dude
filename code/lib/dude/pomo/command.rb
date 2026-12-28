require_relative '../terminal'
require_relative 'timer'
require_relative 'alert'
require_relative 'order'

module Dude
  module Pomo
    def self.command(...) = Command.new(...)

    class Command
      def run(words)
        order = Order.new(words)
        Terminal.abort order.error if order.unknown
        Timer.new(alert: Alert.new(order.flags)).on(order.phase, order.flags)
      end
    end
  end
end
