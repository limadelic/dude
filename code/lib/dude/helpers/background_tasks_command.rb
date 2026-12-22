require 'thor'

module Dude
  module Helpers
    class BackgroundTasksCommand < Thor
      desc "list", "List all background tasks"
      def list
        require_relative '../dudes/background_tasks_cli'
        Dude::Dudes::BackgroundTasksCli.new.list
      end

      desc "kill PID", "Kill a background task"
      def kill(pid)
        require_relative '../dudes/background_tasks_cli'
        Dude::Dudes::BackgroundTasksCli.new.kill(pid)
      end
    end
  end
end
