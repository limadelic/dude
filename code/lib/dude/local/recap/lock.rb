require 'digest'
require 'fileutils'
require 'timeout'

module Dude
  module Local
    module Recap
      class Lock
        LIMIT = 5

        def self.key(local)
          folder = File.join(Dir.home, '.claude', 'dude', 'locks')
          File.join(folder, "#{Digest::SHA1.hexdigest(real(local))}.lock")
        end

        def self.real(local)
          path = File.expand_path(local)
          File.realpath(path)
        rescue SystemCallError
          path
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
        rescue Timeout::Error, SystemCallError
          false
        end
      end
    end
  end
end
