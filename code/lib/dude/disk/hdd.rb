require_relative '../terminal'
require_relative 'launcher'
require_relative 'measured'
require_relative 'report'

module Dude
  module Disk
    def self.hdd(...) = Hdd.new(...)

    class Hdd
      def initialize(measured = Measured.load, launcher = Launcher.new)
        @measured = measured
        @launcher = launcher
      end

      def run
        Terminal.puts(@measured ? Report.new(@measured) : 'no measurement yet')
        @launcher.start
      end
    end
  end
end
