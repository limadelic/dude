require 'securerandom'
require_relative 'reject'
require_relative 'run'

module Dude
  module Guide
    class Live < Run
      LINE = 'dude yolo'
      ASK = 'This starts Claude, the real one, on your machine. y/n'
      WAIT = 5
      LIMIT = 1
      HOLD = 'kill -STOP $$; exec "$@"'

      attr_reader :id

      def initialize(size)
        @id = SecureRandom.urlsafe_base64(16)
        super(['yolo'], size, {})
        hold(size)
      end

      def command(_size, words) = ['sh', '-c', HOLD, 'sh', *DUDE, *words]

      def environment = TERMINAL.merge('DUDE_GUIDE' => nil)

      def type(text)
        limit = now + WAIT
        locked { running { push(text.b, limit) } }
      end

      def resize(size) = locked { running { set(size) } }

      private

      def hold(size)
        return unless settle.stopped?

        start(size)
        Thread.new { sleep LIMIT; guess(size) }
      end

      def start(size)
        @keys.winsize = size
      rescue StandardError
        stop
        raise
      end

      def settle = wait_stop(now + LIMIT) || expire

      def expire
        locked { kill_now unless reap }
        stop
        raise Reject, 503
      end

      def wait_stop(limit)
        loop do
          status = locked { reap(Process::WUNTRACED | Process::WNOHANG) }
          return status if status || now > limit

          sleep STEP
        end
      end

      def guess(size)
        locked { set(size) unless @started || @status }
      rescue IOError
        nil
      end

      def set(size)
        @keys.winsize = size
        return if @started

        @started = true
        Process.kill('CONT', @pid)
      end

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
        count = @keys.write_nonblock(bytes, exception: false)
        return bytes.byteslice(count..) if count.is_a?(Integer)

        room(limit)
        bytes
      end

      def room(limit)
        left = limit - now
        return if left.positive? && @keys.wait_writable(left)

        raise Reject, 503
      end
    end
  end
end
