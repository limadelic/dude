require_relative '../../terminal'
require_relative 'free'
require_relative 'launcher'
require_relative 'lock'
require_relative 'measure'
require_relative 'measured'
require_relative 'report'

module Dude
  module Usage
    module Disk
      class Hdd
        FOLDERS = Measured::FOLDERS

        def initialize(
          measured = Measured.load, launcher = Launcher.new,
          measure = Measure.new, lock = Lock.new, free = Free.new
        )
          @measured = measured
          @launcher = launcher
          @measure = measure
          @lock = lock
          @free = free
        end

        def run
          show(Report.row('free', @free.size))
          @measured ? rows(@measured) : fetch
          @launcher.start
        end

        private

        def fetch
          return if @measure.call { |key, gb| row(key, gb) }

          @lock.wait
          measured = Measured.load
          measured ? rows(measured) : fetch
        end

        def row(key, gb)
          show(Report.row(FOLDERS.key(key), gb))
        end

        def rows(measured)
          Report.new(measured).lines.each { |line| show(line) }
        end

        def show(line)
          Terminal.puts(line)
          Terminal.flush
        end
      end
    end
  end
end
