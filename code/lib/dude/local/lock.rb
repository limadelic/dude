require 'digest'
require 'fileutils'
require 'timeout'

module Dude
  module Local
    class Lock
      LIMIT = 5

      def self.key(local)
        real = File.expand_path(local)
        real = File.realpath(real) if File.exist?(real)
        folder = File.join(Dir.home, '.claude', 'dude', 'locks')
        File.join(folder, "#{Digest::SHA1.hexdigest(real)}.lock")
      end

      def initialize(path, limit = LIMIT)
        @path = path
        @limit = limit
      end

      def call
        file = open
        return yield unless file && held?(file)

        yield
      ensure
        file&.close
      end

      private

      def open
        FileUtils.mkdir_p(File.dirname(@path))
        File.open(@path, File::RDWR | File::CREAT)
      rescue SystemCallError
        nil
      end

      def held?(file)
        Timeout.timeout(@limit) { file.flock(File::LOCK_EX) }
      rescue Timeout::Error
        false
      end
    end
  end
end
