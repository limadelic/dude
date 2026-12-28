require 'open3'

module Dude
  module Commit
    class Check
      def initialize(command)
        @command = command
      end

      def pass?
        output, status = run
        code = status.exitstatus
        print output unless code == 0
        cannot_run unless [0, 1].include?(code)
        code == 0
      end

      private

      def run
        Open3.capture2e(*@command)
      rescue Errno::ENOENT
        cannot_run
      end

      def cannot_run
        abort "failed: cannot run #{@command.join(' ')}"
      end
    end
  end
end
