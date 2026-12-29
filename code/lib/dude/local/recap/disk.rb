require_relative '../../files'

module Dude
  module Local
    module Recap
      class Disk
        MODE = 0o644

        def read(path)
          Files.exist?(path) ? Files.binread(path) : ''.b
        end

        def target(path)
          Files.exist?(path) ? Files.realpath(path) : path
        end

        def replace(path, text)
          Files.tempfile(['.local', '.tmp'], File.dirname(path)) do |file|
            stage(file, text, mode_of(path))
            Files.rename(file.path, path)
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
          Files.exist?(path) ? Files.stat(path).mode & 0o7777 : MODE
        end
      end
    end
  end
end
