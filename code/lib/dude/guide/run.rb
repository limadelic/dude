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
      STEPS = 40

      attr_reader :screen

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
        status.exitstatus || (128 + status.termsig)
      end

      def stop
        [@screen, @keys].each(&:close)
        locked { end_child }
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
          return status if status

          pump
        end
      end

      def end_child
        return if reap

        @started = true
        ask_end
        wait_child
        kill_now unless @status
      end

      def ask_end
        signal('HUP')
        signal('CONT')
      end

      def wait_child
        STEPS.times do
          break if reap

          sleep STEP
        end
      end

      def kill_now
        signal('KILL')
        reap(0)
      end

      def signal(name)
        Process.kill(name, -@pid)
      rescue Errno::ESRCH, Errno::EPERM
        nil
      end
    end
  end
end
