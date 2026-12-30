require_relative '../../files'

module Dude
  module Usage
    module Log
      module WholeLines
        def whole_lines(path, from, stop, &)
          Files.open(path, 'rb') do |file|
            file.seek(from)
            lines(file, from, stop, &)
          end
        end

        private

        def lines(file, pos, stop)
          while pos < stop && (line = file.gets)
            pos += line.bytesize
            break unless line.end_with?("\n")

            yield line.force_encoding('UTF-8')
          end
        end
      end
    end
  end
end
