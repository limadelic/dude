require_relative '../../files'

module Dude
  module Dudes
    module Resume
      def self.disk(...) = Disk.new(...)

      class Disk
        def file?(path) = Files.file?(path)

        def read(path) = Files.text(path)

        def glob(pattern) = Files.glob(pattern)

        def mtime(path) = Files.mtime(path)
      end
    end
  end
end
