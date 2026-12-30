require_relative 'whole_lines'
require_relative '../../files'

module Dude
  module Usage
    module Log
      class Source
        include WholeLines

        def file?(path) = Files.file?(path)

        def size(path) = Files.size(path)

        def glob(pattern) = Files.glob(pattern)

        def read_lines(path, from, stop)
          [].tap do |all|
            whole_lines(path, from, stop) { |line| all << line }
          end
        end
      end
    end
  end
end
