require_relative 'asked'
require_relative 'consent'
require_relative 'failed'
require_relative 'failed_run'
require_relative 'live'
require_relative 'pour'
require_relative 'reject'
require_relative 'run'
require_relative 'typing'

module Dude
  module Guide
    class Prompt
      include Pour
      include Typing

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
        pick(form, words, size)
      rescue Failed, SystemCallError => e
        FailedRun.new(e.message, code(e))
      end

      def pick(form, words, size)
        return Live.new(size) if form['line'] == Live::LINE
        return Asked.new(words, size) if words.first == 'new'

        Run.new(words, size)
      end

      def code(error) = error.is_a?(Failed) ? error.code : 1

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
        begin_run(run)
        reply.stream(headers(run)) { |out| pour(run, io, out) }
      ensure
        close(run)
      end

      def begin_run(run)
        @ending = false
        @run = run
        run.stop if @stopped
      end

      def headers(run) = run.id ? { 'Run' => run.id } : {}
    end
  end
end
