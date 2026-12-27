require_relative 'exit_code'
require_relative '../dudes/hush'

module Dude
  module Launch
    class Program
      def initialize(path: ENV['PATH'], gems: Gem.bindir, files: File,
        process: Process)
        @dirs = [*path.split(':'), gems]
        @files, @process = files, process
      end

      def find(name)
        @dirs.map { File.join(_1, name) }.find { @files.executable?(_1) }
      end

      def run(file, hush: Dudes::Hush)
        hush.run do
          pid = @process.spawn([file, file])
          ExitCode.of(finish(pid))
        end
      end

      private

      def finish(pid)
        @process.wait2(pid).last
      rescue SignalException => error
        stop(pid, error)
        @process.wait2(pid).last
      end

      def stop(pid, error)
        @process.kill(Signal.signame(error.signo), pid)
      rescue Errno::ESRCH
      end
    end
  end
end
