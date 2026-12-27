require 'digest'
require 'fileutils'
require 'timeout'

module Dude
  module Local
    module Recap
      class Lock
        LIMIT = 5

        def self.key(local, files: File)
          folder = File.join(Dir.home, '.claude', 'dude', 'locks')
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
          path, limit = LIMIT, files: File, folders: FileUtils, timer: Timeout
        )
          @path = path
          @limit = limit
          @files = files
          @folders = folders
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
          @folders.mkdir_p(File.dirname(@path))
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
