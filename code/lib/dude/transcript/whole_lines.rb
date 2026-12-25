module Dude
  module Transcript
    module WholeLines
      def each_whole_line(path, from, size, &)
        File.open(path, 'rb') do |file|
          file.seek(from)
          lines(file, size, &)
        end
      end

      private

      def lines(file, size)
        while (line = file.gets) && file.pos <= size
          break unless line.end_with?("\n")

          yield line.force_encoding(Encoding::UTF_8)
        end
      end
    end
  end
end
