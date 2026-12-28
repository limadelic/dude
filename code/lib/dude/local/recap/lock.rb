require 'digest'
require 'timeout'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Local
    module Recap
      def self.lock = Lock

      class Lock
        LIMIT = 5

        def self.key(local)
          folder = File.join(Env.claude, 'dude', 'locks')
          digest = Digest::SHA1.hexdigest(real(local))
          File.join(folder, "#{digest}.lock")
        end

        def self.real(local)
          path = File.expand_path(local)
          Files.realpath(path)
        rescue SystemCallError
          path
        end

        def initialize(path, limit = LIMIT, timer: Timeout)
          @path = path
          @limit = limit
          @timer = timer
        end

        def call
          file = open
          lock(file) if file
          yield
        ensure
          file&.close
        end

        private

        def open
          Files.mkdir_p(File.dirname(@path))
          Files.open(@path, File::RDWR | File::CREAT)
        rescue SystemCallError
          nil
        end

        def lock(file)
          @timer.timeout(@limit) { file.flock(File::LOCK_EX) }
        rescue Timeout::Error, SystemCallError
          nil
        end
      end
    end
  end
end
