require_relative 'exit_code'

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

      def run(file)
        pid = @process.spawn([file, file])
        ExitCode.of(finish(pid))
      end

      private

      def finish(pid)
        @process.wait2(pid).last
      rescue SignalException => error
        raise if error.is_a?(Interrupt)

        @process.kill(Signal.signame(error.signo), pid)
        @process.wait2(pid).last
      end
    end
  end
end
