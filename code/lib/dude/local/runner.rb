require 'timeout'

module Dude
  module Local
    class Runner
      LIMIT = 240

      def initialize(argv, opts)
        @argv = argv
        @opts = opts
      end

      def success?(limit)
        pid = Process.spawn(*@argv, **@opts)
        wait(pid, limit)
      rescue SystemCallError
        false
      end

      private

      def wait(pid, limit)
        Timeout.timeout(limit) { Process.wait2(pid).last.success? }
      rescue Timeout::Error
        kill(pid)
        false
      end

      def kill(pid)
        Process.kill('KILL', pid)
        Process.wait(pid)
      rescue SystemCallError
        nil
      end
    end
  end
end
