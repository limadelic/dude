module Dude
  module Dudes
    module Resume
      class Disk
        def file?(path) = File.file?(path)

        def read(path) = File.read(path)

        def glob(pattern) = Dir.glob(pattern)

        def mtime(path) = File.mtime(path)
      end
    end
  end
end
