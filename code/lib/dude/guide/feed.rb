require_relative 'reject'

module Dude
  module Guide
    module Feed
      WAIT = 5

      def type(text)
        push(text.b, now + WAIT)
      end

      def resize(size) = locked { running { set(size) } }

      private

      def running
        raise Reject, 410 if reap

        yield
      rescue IOError, SystemCallError
        raise Reject, 410
      end

      def push(bytes, limit)
        bytes = put(bytes, limit) until bytes.empty?
      end

      def put(bytes, limit)
        count = locked { write(bytes) }
        return bytes.byteslice(count..) if count.is_a?(Integer)

        room(limit)
        bytes
      end

      def write(bytes)
        running { @keys.write_nonblock(bytes, exception: false) }
      end

      def room(limit)
        left = limit - now
        return if left.positive? && @keys.wait_writable(left)

        raise Reject, 503
      rescue IOError, SystemCallError
        raise Reject, 410
      end
    end
  end
end
