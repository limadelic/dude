module Dude
  module Transcript
    module WholeLines
      def each_whole_line(path, from, stop, &)
        File.open(path, 'rb') do |file|
          file.seek(from)
          lines(file, from, stop, &)
        end
      end

      private

      def lines(file, pos, stop)
        while pos < stop && (line = file.gets)
          pos += line.bytesize
          break unless line.end_with?("\n")

          yield line.force_encoding(Encoding::UTF_8)
        end
      end
    end
  end
end
