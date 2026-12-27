require_relative 'whole_lines'

module Dude
  module Transcript
    class LogDisk
      include WholeLines

      def file?(path) = File.file?(path)

      def size(path) = File.size(path)

      def glob(pattern) = Dir.glob(pattern)

      def read_lines(path, from, stop)
        [].tap do |all|
          each_whole_line(path, from, stop) { |line| all << line }
        end
      end
    end
  end
end
