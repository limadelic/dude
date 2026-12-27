require 'tempfile'

module Dude
  module Local
    module Recap
      class Disk
        MODE = 0o644

        def initialize(files: File, tempfile: Tempfile)
          @files = files
          @tempfile = tempfile
        end

        def read(path)
          @files.exist?(path) ? @files.binread(path) : ''.b
        end

        def target(path)
          @files.exist?(path) ? @files.realpath(path) : path
        end

        def replace(path, text)
          @tempfile.create(['.local', '.tmp'], File.dirname(path)) do |file|
            stage(file, text, mode_of(path))
            @files.rename(file.path, path)
          end
        end

        private

        def stage(file, text, mode)
          file.chmod(mode)
          file.binmode
          file.write(text)
          file.close
        end

        def mode_of(path)
          @files.exist?(path) ? @files.stat(path).mode & 0o7777 : MODE
        end
      end
    end
  end
end
