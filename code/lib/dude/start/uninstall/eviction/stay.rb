require_relative '../../../files'
require_relative '../git_check'
require_relative 'jobs'
require_relative 'shape'

module Dude
  module Start
    class Uninstall
      class Eviction
        class Stay
          REASON = GitCheck::REASON

          def initialize(
            shape = Shape.new, jobs = Jobs.new, git = GitCheck.new
          )
            @shape = shape
            @jobs = jobs
            @git = git
          end

          def reason(name, home, rows)
            @shape.reason(name, home, rows) ||
              @jobs.reason(name, home, rows[name]['id']) ||
              (REASON if @git.tracked?(home))
          end
        end
      end
    end
  end
end
