require 'fileutils'

module Dude
  class Uninstall
    class Backup
      def initialize(tools: FileUtils)
        @tools = tools
      end

      def copy(from, to) = @tools.cp(from, to)
    end
  end
end
