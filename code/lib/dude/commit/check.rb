require 'open3'

module Dude
  module Commit
    class Check
      def initialize(command, shell: Open3)
        @command = command
        @shell = shell
      end

      def pass?
        output, status = run
        print output unless status.success?
        cannot_run if status.exitstatus == 127
        status.success?
      end

      private

      def run
        @shell.capture2e(*@command)
      rescue Errno::ENOENT
        cannot_run
      end

      def cannot_run
        abort "failed: cannot run #{@command.join(' ')}"
      end
    end
  end
end
