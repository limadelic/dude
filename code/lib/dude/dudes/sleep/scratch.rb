require 'fileutils'

module Dude
  module Dudes
    module Sleep
      class Scratch
        def initialize(job, home: Dir.home, files: File, dirs: Dir,
          tools: FileUtils)
          @job = job
          @home = home
          @files = files
          @dirs = dirs
          @tools = tools
        end

        def park
          return unless @files.directory?(tmp) && !@dirs.empty?(tmp)

          @tools.mkdir_p(@files.dirname(parked))
          @files.rename(tmp, parked)
        end

        def restore(job)
          return unless @files.directory?(parked)

          move_back(job)
        rescue Errno::EACCES
          nil
        end

        private

        def move_back(job)
          target = @files.join(@home, '.claude', 'jobs', job, 'tmp')
          return @files.rename(parked, target) unless @files.directory?(target)

          merge(target)
          @dirs.rmdir(parked) if @dirs.empty?(parked)
        end

        def merge(target)
          raise Errno::EACCES unless movable?(target)

          @dirs.children(parked).each do |name|
            next if @files.exist?(@files.join(target, name))

            move(@files.join(parked, name), @files.join(target, name))
          end
        end

        def movable?(target)
          [parked, target].all? { |dir| @files.writable?(dir) }
        end

        def move(from, to)
          locked?(from) ? move_locked(from, to) : @files.rename(from, to)
        end

        def move_locked(from, to)
          mode = @files.stat(from).mode & 0o777
          @files.chmod(0o700, from)
          @files.rename(from, to)
        ensure
          @files.chmod(mode, @files.exist?(to) ? to : from)
        end

        def locked?(path)
          @files.lstat(path).directory? && !@files.writable?(path)
        end

        def tmp
          @files.join(@home, '.claude', 'jobs', @job, 'tmp')
        end

        def parked
          @files.join(@home, '.claude', 'dude', 'off', @job)
        end
      end
    end
  end
end
