require_relative '../../clock'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Dudes
    module Sleep
      class Scratch
        def initialize(job, home: Env.home, files: Files,
          base: Env.fetch('DUDE_SCRATCH', '/tmp/dude/off'))
          @job, @home, @files = job, home, files
          @base = base
        end

        def park
          return unless @files.directory?(tmp) && !@files.empty?(tmp)

          @files.mkdir_p(@base, mode: 0o700)
          set_aside if @files.directory?(parked)
          @files.mv(tmp, parked)
        end

        def restore(job)
          from = [parked, old_place].find { |dir| @files.directory?(dir) }
          move_back(job, from) if from
        rescue Errno::EACCES
          nil
        end

        private

        def set_aside
          restore(@job) unless @files.empty?(parked)
          @files.mv(parked, aside) if @files.directory?(parked)
        end

        def aside
          File.join(@base, "#{@job}.#{Clock.now.to_i}")
        end

        def move_back(job, from)
          target = File.join(@home, '.claude', 'jobs', job, 'tmp')
          return @files.mv(from, target) unless @files.directory?(target)

          merge(from, target)
          @files.rmdir(from) if @files.empty?(from)
        end

        def merge(from, target)
          raise Errno::EACCES unless movable?(from, target)

          @files.children(from).each do |name|
            next if @files.exist?(File.join(target, name))

            move(File.join(from, name), File.join(target, name))
          end
        end

        def movable?(from, target)
          [from, target].all? { |dir| @files.writable?(dir) }
        end

        def move(from, to)
          locked?(from) ? move_locked(from, to) : @files.mv(from, to)
        end

        def move_locked(from, to)
          mode = @files.stat(from).mode & 0o777
          @files.chmod(0o700, from)
          @files.mv(from, to)
        ensure
          @files.chmod(mode, @files.exist?(to) ? to : from)
        end

        def locked?(path)
          @files.lstat(path).directory? && !@files.writable?(path)
        end

        def tmp
          File.join(@home, '.claude', 'jobs', @job, 'tmp')
        end

        def parked
          File.join(@base, @job)
        end

        def old_place
          File.join(@home, '.claude', 'dude', 'off', @job)
        end
      end
    end
  end
end
