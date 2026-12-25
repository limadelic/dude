module Dude
  module Transcript
    module WholeLines
      def each_whole_line(path, from, size, budget = size - from, &)
        File.open(path, 'rb') do |file|
          file.seek(from)
          lines(file, from, size, from + budget, &)
        end
      end

      private

      def lines(file, pos, size, stop)
        while pos < stop && (line = file.gets)
          pos += line.bytesize
          break if pos > size || !line.end_with?("\n")

          yield line.force_encoding(Encoding::UTF_8)
        end
      end
    end
  end
end
