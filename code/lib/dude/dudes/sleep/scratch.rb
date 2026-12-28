require 'fileutils'
require_relative '../../clock'

module Dude
  module Dudes
    module Sleep
      class Scratch
        def initialize(job, home: Dir.home, files: File, dirs: Dir,
          tools: FileUtils, base: ENV.fetch('DUDE_SCRATCH', '/tmp/dude/off'))
          @job, @home, @files, @dirs, @tools =
            job, home, files, dirs, tools
          @base = base
        end

        def park
          return unless @files.directory?(tmp) && !@dirs.empty?(tmp)

          @tools.mkdir_p(@base, mode: 0o700)
          set_aside if @files.directory?(parked)
          @tools.mv(tmp, parked)
        end

        def restore(job)
          from = [parked, old_place].find { |dir| @files.directory?(dir) }
          move_back(job, from) if from
        rescue Errno::EACCES
          nil
        end

        private

        def set_aside
          restore(@job) unless @dirs.empty?(parked)
          @tools.mv(parked, aside) if @files.directory?(parked)
        end

        def aside
          @files.join(@base, "#{@job}.#{Clock.now.to_i}")
        end

        def move_back(job, from)
          target = @files.join(@home, '.claude', 'jobs', job, 'tmp')
          return @tools.mv(from, target) unless @files.directory?(target)

          merge(from, target)
          @dirs.rmdir(from) if @dirs.empty?(from)
        end

        def merge(from, target)
          raise Errno::EACCES unless movable?(from, target)

          @dirs.children(from).each do |name|
            next if @files.exist?(@files.join(target, name))

            move(@files.join(from, name), @files.join(target, name))
          end
        end

        def movable?(from, target)
          [from, target].all? { |dir| @files.writable?(dir) }
        end

        def move(from, to)
          locked?(from) ? move_locked(from, to) : @tools.mv(from, to)
        end

        def move_locked(from, to)
          mode = @files.stat(from).mode & 0o777
          @files.chmod(0o700, from)
          @tools.mv(from, to)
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
          @files.join(@base, @job)
        end

        def old_place
          @files.join(@home, '.claude', 'dude', 'off', @job)
        end
      end
    end
  end
end
