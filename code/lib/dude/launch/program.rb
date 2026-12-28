require_relative 'exit_code'
require_relative '../env'
require_relative '../shell'
require_relative '../files'

module Dude
  module Launch
    class Program
      def initialize(path: Env['PATH'], gems: Gem.bindir)
        @dirs = [*path.split(':'), gems]
      end

      def find(name)
        @dirs.map { File.join(_1, name) }.find { Files.executable?(_1) }
      end

      def run(file)
        pid = Shell.launch([file, file])
        ExitCode.of(finish(pid))
      end

      private

      def finish(pid)
        Shell.wait(pid)
      rescue SignalException => error
        raise if error.is_a?(Interrupt)

        Shell.kill(Signal.signame(error.signo), pid)
        Shell.wait(pid)
      end
    end
  end
end
