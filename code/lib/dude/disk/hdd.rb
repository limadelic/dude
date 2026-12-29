require_relative '../terminal'
require_relative 'launcher'
require_relative 'lock'
require_relative 'measure'
require_relative 'measured'
require_relative 'report'

module Dude
  module Disk
    class Hdd
      def initialize(
        measured = Measured.load, launcher = Launcher.new,
        measure = Measure.new, lock = Lock.new
      )
        @measured = measured
        @launcher = launcher
        @measure = measure
        @lock = lock
      end

      def run
        @measured ||= fetch
        Terminal.puts(Report.new(@measured))
        @launcher.start
      end

      private

      def fetch
        @lock.wait
        Measured.load || measure
      end

      def measure
        @measure.call
        Measured.load
      end
    end
  end
end
