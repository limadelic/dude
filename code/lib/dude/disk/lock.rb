require_relative '../clock'
require_relative '../env'
require_relative '../files'

module Dude
  module Disk
    class Lock
      HOUR = 60 * 60

      def initialize(path = File.join(Env.claude, 'dude', 'disk.lock'))
        @path = path
      end

      def start
        return unless due?

        Files.mkdir_p(File.dirname(@path))
        Files.write(@path, '')
        yield
      end

      def hold
        Files.open(@path, File::RDWR | File::CREAT) do |file|
          yield if file.flock(File::LOCK_EX | File::LOCK_NB)
        end
      end

      private

      def due?
        Clock.now - Files.mtime(@path) >= HOUR
      rescue Errno::ENOENT
        true
      end
    end
  end
end
