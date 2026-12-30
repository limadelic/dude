require_relative '../../shell'
require_relative '../../terminal'

module Dude
  module Start
    module Commit
      class Check
        def initialize(command)
          @command = command
        end

        def pass?
          output, status = result
          code = status.exitstatus
          Terminal.print output unless code == 0
          cannot_run unless [0, 1].include?(code)
          code == 0
        end

        private

        def result
          output, status = Shell.capture2e(*@command)
          cannot_run unless status
          [output, status]
        end

        def cannot_run
          Terminal.abort "cannot run #{@command.join(' ')}"
        end
      end
    end
  end
end
