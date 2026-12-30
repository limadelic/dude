require_relative '../../files'

module Dude
  module Claude
    module Settings
      class Swap
        def write(path, body, mode)
          Files.mkdir_p(File.dirname(path))
          Files.tempfile(['.settings', '.tmp'], File.dirname(path)) do |file|
            stage(file, body, mode)
            Files.rename(file.path, path)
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
end
