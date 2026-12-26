require 'pty'
require 'io/console'
require 'rbconfig'

module Dude
  module Guide
    class Run
      DUDE = [RbConfig.ruby, File.expand_path('../../../bin/dude', __dir__)]
      TERMINAL = {
        'TERM' => 'xterm-256color', 'COLORTERM' => 'truecolor',
        'CLAUDE_CODE_SESSION_ID' => nil
      }
      SIZE = 'stty rows "$1" cols "$2" <&2; shift 2; exec "$@"'
      STEP = 0.05

      attr_reader :screen

      def id = nil

      def initialize(words, size, input = { in: File::NULL })
        @lock = Mutex.new
        argv = command(size, words)
        @screen, @keys, @pid = PTY.spawn(environment, *argv, **input)
      end

      def environment = TERMINAL.merge('DUDE_GUIDE' => '1')

      def command(size, words)
        ['sh', '-c', SIZE, 'sh', *size.map(&:to_s), *DUDE, *words]
      end

      def read
        @screen.readpartial(4096)
      rescue EOFError, IOError, Errno::EIO
        nil
      end

      def code
        status = wait_status
        return 137 unless status

        status.exitstatus || (128 + status.termsig)
      end

      def stop
        return if @gone

        [@screen, @keys].each(&:close)
        locked { ask_end }
        wait_end
        finish
      end

      private

      def pump
        @screen.wait_readable(STEP) && read || sleep(STEP)
      rescue IOError
        sleep STEP
      end

      def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      def locked(&) = @lock.synchronize(&)

      def reap(flags = Process::WNOHANG)
        return @status if @status

        status = Process.waitpid2(@pid, flags)&.last
        @status = status unless status&.stopped?
        status
      end

      def wait_status
        loop do
          status = locked { reap }
          return status if status || @gone

          pump
        end
      end

      def finish
        locked { kill_now }
        wait_end
        @gone = true
      end

      def ask_end
        return if @started || reap

        @started = true
        signal('HUP')
        signal('CONT')
      end

      def wait_end
        limit = now + grace
        sleep STEP until locked { reap } || now > limit
      end

      def grace = 2

      def kill_now
        return if @killed || reap

        @killed = true
        signal('KILL')
      end

      def signal(name)
        Process.kill(name, -@pid)
      rescue Errno::ESRCH, Errno::EPERM
        nil
      end
    end
  end
end
