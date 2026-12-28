require_relative '../files'

module Dude
  module Settings
    class Swap
      def initialize(files: Files)
        @files = files
      end

      def write(path, body, mode)
        @files.mkdir_p(File.dirname(path))
        @files.tempfile(['.settings', '.tmp'], File.dirname(path)) do |file|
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
