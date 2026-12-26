require_relative 'live'
require_relative 'reject'

module Dude
  module Guide
    module Typing
      def keys(form)
        live(form).type(form['keys'] || raise(Reject, 400))
      end

      def size(form) = live(form).resize(area(form))

      def stop
        @stopped = true
        @run&.stop
      end

      private

      def live(form)
        run = @run
        return run if run.is_a?(Live) && run.id == form['run']

        raise Reject, 410
      end
    end
  end
end
