require 'fileutils'

module Dude
  module Dom
    class Folder
      def initialize(files = File, dirs = Dir, tools = FileUtils)
        @files = files
        @dirs = dirs
        @tools = tools
      end

      def path = @dirs.pwd

      def link(links)
        @tools.mkdir_p(dir)
        links.each { @files.symlink(_1, File.join(dir, _2)) }
      end

      private

      def dir = File.join(@dirs.home, 'dom')
    end
  end
end
