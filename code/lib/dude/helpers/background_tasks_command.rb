require_relative 'command'

module Dude
  module Helpers
    class BackgroundTasksCommand < Command
      def self.group = 'background_tasks'

      desc "list", "List all background tasks"
      def list
        require_relative '../pubs/background_tasks_cli'
        Dude::Pubs::BackgroundTasksCli.new.list
      end

      desc "kill PID", "Kill a background task"
      def kill(pid)
        require_relative '../pubs/background_tasks_cli'
        Dude::Pubs::BackgroundTasksCli.new.kill(pid)
      end
    end
  end
end
