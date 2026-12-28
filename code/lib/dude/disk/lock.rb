require 'fileutils'
require_relative '../clock'

module Dude
  module Disk
    class Lock
      HOUR = 60 * 60

      def initialize(path = File.join(Dir.home, '.claude', 'dude', 'disk.lock'))
        @path = path
      end

      def start
        return unless due?

        FileUtils.mkdir_p(File.dirname(@path))
        File.write(@path, '')
        yield
      end

      def hold
        File.open(@path, File::RDWR | File::CREAT) do |file|
          yield if file.flock(File::LOCK_EX | File::LOCK_NB)
        end
      end

      private

      def due?
        Clock.now - File.mtime(@path) >= HOUR
      rescue Errno::ENOENT
        true
      end
    end
  end
end
