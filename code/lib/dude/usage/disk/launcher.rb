require_relative 'lock'
require_relative '../../shell'

module Dude
  module Usage
    module Disk
      class Launcher
        FILE = File.join(__dir__, 'measure.rb')
        CODE = 'Dude::Usage::Disk::Measure.new.call'.freeze
        COMMAND = [
          'nice', '-n', '10', RbConfig.ruby, '-EUTF-8', '-r', FILE, '-e', CODE
        ].freeze
        def initialize(lock = Lock.new)
          @lock = lock
        end

        def start
          @lock.start do
            Shell.detach(Shell.launch_quiet(*COMMAND, pgroup: true))
          end
        end
      end
    end
  end
end
