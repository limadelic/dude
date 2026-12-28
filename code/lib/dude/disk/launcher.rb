require_relative 'lock'
require_relative '../shell'

module Dude
  module Disk
    def self.launcher(...) = Launcher.new(...)

    class Launcher
      FILE = File.join(__dir__, 'measure.rb')
      CODE = 'Dude::Disk::Measure.new.call'.freeze
      COMMAND = [
        'nice', '-n', '10', RbConfig.ruby, '-EUTF-8', '-r', FILE, '-e', CODE
      ].freeze
      QUIET = {
        in: File::NULL, out: File::NULL, err: File::NULL, pgroup: true
      }.freeze

      def initialize(lock = Lock.new)
        @lock = lock
      end

      def start
        @lock.start { Shell.detach(Shell.launch(*COMMAND, **QUIET)) }
      end
    end
  end
end
