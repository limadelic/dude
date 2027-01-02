require_relative '../../clock'
require_relative '../../env'
require_relative '../../files'

module Dude
  module Usage
    module Disk
      class Lock
        HOUR = 60 * 60

        def initialize(path = File.join(Env.claude, 'dude', 'disk.lock'))
          @path = path
        end

        def start
          return unless due?

          make
          Files.write(@path, '', mode: 'w')
          yield
        end

        def hold
          open_file do |file|
            yield if Files.try_lock(file)
          end
        end

        def wait
          open_file { |file| Files.lock(file) }
        end

        private

        def open_file(&)
          make
          Files.open_lock(@path, &)
        end

        def make = Files.mkdir_p(File.dirname(@path))

        def due?
          stat = Files.seen(@path)
          !stat || Clock.now - stat.mtime >= HOUR
        end
      end
    end
  end
end
