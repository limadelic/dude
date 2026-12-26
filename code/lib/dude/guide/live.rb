require 'securerandom'
require_relative 'reject'
require_relative 'run'

module Dude
  module Guide
    class Live < Run
      LINE = 'dude yolo'
      ASK = 'This starts Claude, the real one, on your machine. y/n'
      WAIT = 5
      STEP = 0.05
      STEPS = 40
      LIMIT = 1
      HOLD = 'kill -STOP $$; exec "$@"'

      attr_reader :id

      def initialize(size)
        @id = SecureRandom.urlsafe_base64(16)
        @typing, @ending, @starting = Array.new(3) { Mutex.new }
        super(['yolo'], size, {})
        hold(size)
      end

      def command(_size, words) = ['sh', '-c', HOLD, 'sh', *DUDE, *words]

      def environment = TERMINAL.merge('DUDE_GUIDE' => nil)

      def type(text)
        limit = now + WAIT
        running { @typing.synchronize { push(text.b, limit) } }
      end

      def resize(size) = @starting.synchronize { running { set(size) } }

      def stop = @ending.synchronize { super }

      private

      def hold(size)
        status = settle
        return ended(status) unless status.stopped?

        @keys.winsize = size
        Thread.new { sleep LIMIT; guess(size) }
      end

      def settle
        status = wait_stop(now + LIMIT)
        return status if status

        expire
      end

      def expire
        Process.kill('KILL', -@pid)
        ended(Process.waitpid2(@pid).last)
        stop
        raise Reject, 503
      end

      def wait_stop(limit)
        loop do
          _, status = Process.waitpid2(@pid, Process::WUNTRACED | Process::WNOHANG)
          return status if status || now > limit

          sleep STEP
        end
      end

      def ended(status)
        @status, @started, @reaped = status, true, true
      end

      def wait = @status

      def take = @starting.synchronize { super }

      def kill(pid)
        super unless @reaped
      end

      def guess(size) = @starting.synchronize { set(size) if @pid && !@started }

      def set(size)
        @keys.winsize = size
        return if @started

        @started = true
        Process.kill('CONT', @pid)
      end

      def running
        raise Reject, 410 unless @pid && !@reaped

        yield
      rescue IOError, SystemCallError
        raise Reject, 410
      end

      def push(bytes, limit)
        bytes = put(bytes, limit) until bytes.empty?
      end

      def put(bytes, limit)
        raise Reject, 410 unless @pid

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

      def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      def finish(pid)
        hang_up(pid)
        STEPS.times { still?(pid) }
        super
      end

      def hang_up(pid)
        @starting.synchronize do
          @started = true
          Process.kill('HUP', -pid)
          Process.kill('CONT', -pid)
        end
      end

      def still?(pid)
        sleep STEP
        Process.kill(0, -pid)
      end
    end
  end
end
