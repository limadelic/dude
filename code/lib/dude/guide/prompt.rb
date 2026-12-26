require_relative 'consent'
require_relative 'failed'
require_relative 'failed_run'
require_relative 'reject'
require_relative 'run'

module Dude
  module Guide
    class Prompt
      BUSY = "one command at a time\n"
      WAIT = 3.5
      STEP = 0.05

      def initialize
        @gate = Mutex.new
        @consent = Consent.new
        @ending = false
      end

      def call(form, io, reply)
        size = area(form)
        alone { play(run(form, size), io, reply) }
      end

      private

      def run(form, size)
        words = @consent.words(*form.values_at('line', 'code'))
        Run.new(words, size)
      rescue Failed, SystemCallError => e
        FailedRun.new(e.message)
      end

      def area(form) = form.values_at('rows', 'cols').map { lines(_1) }

      def alone
        raise Reject.new(409, BUSY) unless taken

        yield
      ensure
        @gate.unlock if @gate.owned?
      end

      def taken(limit = now + WAIT)
        return true if @gate.try_lock
        return false unless @ending && now < limit

        sleep STEP
        taken(limit)
      end

      def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      def lines(text)
        number = Integer(text, 10, exception: false)
        return number if number&.between?(1, 500)

        raise Reject, 400
      end

      def play(run, io, reply)
        @ending = false
        @run = run
        reply.stream { |out| pour(run, io, out) }
      ensure
        close(run)
      end

      def pour(run, io, out)
        return unless copy(run, io, out)

        mark = end_mark(run)
        close(run)
        out << mark
      end

      def close(run)
        return unless @run.equal?(run)

        @ending = true
        run.stop
        @run = nil
        @gate.unlock if @gate.owned?
      end

      def end_mark(run) = "\e]777;exit=#{run.code}\a"

      def copy(run, io, out)
        while here?(run, io)
          text = run.read or return true
          out << text
        end
      end

      def here?(run, io)
        loop do
          ready, = IO.select([run.screen, io])
          return false if ready.include?(io) && gone?(io)
          return true if ready.include?(run.screen)
        end
      end

      def gone?(io) = io.read_nonblock(1024, exception: false).nil?
    end
  end
end
