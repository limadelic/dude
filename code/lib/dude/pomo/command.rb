require_relative 'phase'
require_relative 'timer'
require_relative 'alert'
require_relative 'order'

module Dude
  module Pomo
    class Command
      def run(words)
        order = Order.new(words)
        abort order.error if order.unknown
        alert = Alert.new(sound: order.sound?, msg: order.msg?)
        Timer.new(alert: alert).on(Phase.named(order.label), order.flags)
      end
    end
  end
end
