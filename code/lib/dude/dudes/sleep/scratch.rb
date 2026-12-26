require 'fileutils'

module Dude
  module Dudes
    module Sleep
      class Scratch
        def initialize(job, home: Dir.home)
          @job = job
          @home = home
        end

        def park
          return unless File.directory?(tmp) && !Dir.empty?(tmp)

          FileUtils.mkdir_p(File.dirname(parked))
          File.rename(tmp, parked)
        end

        def restore(job)
          return unless File.directory?(parked)

          move_back(job)
        rescue Errno::EACCES
          nil
        end

        private

        def move_back(job)
          target = File.join(@home, '.claude', 'jobs', job, 'tmp')
          return File.rename(parked, target) unless File.directory?(target)

          merge(target)
          Dir.rmdir(parked) if Dir.empty?(parked)
        end

        def merge(target)
          raise Errno::EACCES unless movable?(target)

          Dir.children(parked).each do |name|
            next if File.exist?(File.join(target, name))

            move(File.join(parked, name), File.join(target, name))
          end
        end

        def movable?(target)
          [parked, target].all? { |dir| File.writable?(dir) }
        end

        def move(from, to)
          locked?(from) ? move_locked(from, to) : File.rename(from, to)
        end

        def move_locked(from, to)
          mode = File.stat(from).mode & 0o777
          File.chmod(0o700, from)
          File.rename(from, to)
        ensure
          File.chmod(mode, File.exist?(to) ? to : from)
        end

        def locked?(path)
          File.lstat(path).directory? && !File.writable?(path)
        end

        def tmp
          File.join(@home, '.claude', 'jobs', @job, 'tmp')
        end

        def parked
          File.join(@home, '.claude', 'dude', 'off', @job)
        end
      end
    end
  end
end
