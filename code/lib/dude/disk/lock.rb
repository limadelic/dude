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
        Files.open_lock(@path) do |file|
          yield if Files.try_lock(file)
        end
      end

      private

      def due?
        stat = Files.seen(@path)
        !stat || Clock.now - stat.mtime >= HOUR
      end
    end
  end
end
