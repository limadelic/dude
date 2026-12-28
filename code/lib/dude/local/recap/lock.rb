require 'digest'
require 'timeout'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Local
    module Recap
      class Lock
        LIMIT = 5

        def self.key(local, files: Files)
          folder = File.join(Env.claude, 'dude', 'locks')
          digest = Digest::SHA1.hexdigest(real(local, files))
          File.join(folder, "#{digest}.lock")
        end

        def self.real(local, files)
          path = File.expand_path(local)
          files.realpath(path)
        rescue SystemCallError
          path
        end

        def initialize(
          path, limit = LIMIT, files: Files, timer: Timeout
        )
          @path = path
          @limit = limit
          @files = files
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
          @files.mkdir_p(File.dirname(@path))
          @files.open(@path, File::RDWR | File::CREAT)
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
