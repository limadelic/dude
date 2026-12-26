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

      attr_reader :screen

      def initialize(words, size, input = { in: File::NULL })
        argv = command(size, words)
        @screen, @keys, @pid = PTY.spawn(environment, *argv, **input)
      end

      def environment = TERMINAL.merge('DUDE_GUIDE' => '1')

      def command(size, words)
        ['sh', '-c', SIZE, 'sh', *size.map(&:to_s), *DUDE, *words]
      end

      def read
        @screen.readpartial(4096)
      rescue EOFError, Errno::EIO
        nil
      end

      def code
        raise IOError unless @pid

        status = wait
        @pid = nil
        status.exitstatus || (128 + status.termsig)
      end

      def stop
        pid = take
        kill(pid) if pid
        [@screen, @keys].each(&:close)
      end

      private

      def wait = Process.wait2(@pid).last

      def take = @pid.tap { @pid = nil }

      def kill(pid)
        Process.detach(pid)
        finish(pid)
      rescue Errno::ESRCH, Errno::EPERM
        nil
      end

      def finish(pid) = Process.kill('KILL', -pid)
    end
  end
end
