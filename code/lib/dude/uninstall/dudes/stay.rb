require_relative '../../files'
require_relative '../git_check'
require_relative 'jobs'
require_relative 'shape'

module Dude
  class Uninstall
    class Dudes
      class Stay
        def initialize(
          shape = Shape.new(Files), jobs = Jobs.new, git = GitCheck.new
        )
          @shape = shape
          @jobs = jobs
          @git = git
        end

        def reason(name, home, rows)
          @shape.reason(name, home, rows) ||
            @jobs.reason(name, home, rows[name]['id']) ||
            (GitCheck::REASON if @git.tracked?(home))
        end
      end
    end
  end
end
