require_relative 'exit_code'
require_relative '../shell'

module Dude
  module Launch
    class Program
      def initialize(path: ENV['PATH'], gems: Gem.bindir, files: File,
        shell: Shell)
        @dirs = [*path.split(':'), gems]
        @files, @shell = files, shell
      end

      def find(name)
        @dirs.map { File.join(_1, name) }.find { @files.executable?(_1) }
      end

      def run(file)
        pid = @shell.launch([file, file])
        ExitCode.of(finish(pid))
      end

      private

      def finish(pid)
        @shell.wait(pid)
      rescue SignalException => error
        raise if error.is_a?(Interrupt)

        @shell.kill(Signal.signame(error.signo), pid)
        @shell.wait(pid)
      end
    end
  end
end
