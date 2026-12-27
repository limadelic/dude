require 'fileutils'
require 'tempfile'

module Dude
  module Settings
    class Swap
      def initialize(dirs: FileUtils, temp: Tempfile, files: File)
        @dirs = dirs
        @temp = temp
        @files = files
      end

      def write(path, body, mode)
        @dirs.mkdir_p(File.dirname(path))
        @temp.create(['.settings', '.tmp'], File.dirname(path)) do |file|
          stage(file, body, mode)
          @files.rename(file.path, path)
        end
      end

      private

      def stage(file, body, mode)
        file.chmod(mode)
        file.binmode
        file.write(body)
        file.close
      end
    end
  end
end
