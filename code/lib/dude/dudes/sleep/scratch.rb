require_relative '../../clock'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Dudes
    module Sleep
      class Scratch
        def initialize(job, home: Env.home,
          base: Env.fetch('DUDE_SCRATCH', '/tmp/dude/off'))
          @job, @home = job, home
          @base = base
        end

        def park
          return unless Files.directory?(tmp) && !Files.empty?(tmp)

          Files.mkdir_p(@base, mode: 0o700)
          set_aside if Files.directory?(parked)
          Files.mv(tmp, parked)
        end

        def restore(job)
          from = [parked, old_place].find { |dir| Files.directory?(dir) }
          move_back(job, from) if from
        rescue Errno::EACCES
          nil
        end

        private

        def set_aside
          restore(@job) unless Files.empty?(parked)
          Files.mv(parked, aside) if Files.directory?(parked)
        end

        def aside
          File.join(@base, "#{@job}.#{Clock.now.to_i}")
        end

        def move_back(job, from)
          target = File.join(@home, '.claude', 'jobs', job, 'tmp')
          return Files.mv(from, target) unless Files.directory?(target)

          merge(from, target)
          Files.rmdir(from) if Files.empty?(from)
        end

        def merge(from, target)
          raise Errno::EACCES unless movable?(from, target)

          Files.children(from).each do |name|
            next if Files.exist?(File.join(target, name))

            move(File.join(from, name), File.join(target, name))
          end
        end

        def movable?(from, target)
          [from, target].all? { |dir| Files.writable?(dir) }
        end

        def move(from, to)
          locked?(from) ? move_locked(from, to) : Files.mv(from, to)
        end

        def move_locked(from, to)
          mode = Files.stat(from).mode & 0o777
          Files.chmod(0o700, from)
          Files.mv(from, to)
        ensure
          Files.chmod(mode, Files.exist?(to) ? to : from)
        end

        def locked?(path)
          Files.lstat(path).directory? && !Files.writable?(path)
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
