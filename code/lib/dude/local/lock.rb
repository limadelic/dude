require 'fileutils'

module Dude
  module Local
    class Lock
      def initialize(path)
        @path = path
      end

      def call
        FileUtils.mkdir_p(File.dirname(@path))
        File.open(@path, File::RDWR | File::CREAT) do |file|
          file.flock(File::LOCK_EX)
          yield
        end
      end
    end
  end
end
