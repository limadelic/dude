require_relative '../../env'
require_relative '../../files'
require_relative '../../claude/job/find'

module Dude
  module Dudes
    module Resume
      class JobState
        Find = Claude::Job::Find

        def initialize(session, finder: Find)
          @session = session
          @finder = finder
        end

        def broken?
          return false if job_path

          Files.file?(own_path) && !parsed?(own_path)
        end

        def flags
          state = read_job(job_path)
          state&.key?('respawnFlags') ? Array(state['respawnFlags']) : nil
        end

        private

        def job_path
          @finder.session(@session)
        end

        def own_path
          "#{Env.claude}/jobs/#{@session[0, 8]}/state.json"
        end

        def read_job(path)
          Files.data(path && Files.text(path))
        end

        def parsed?(path)
          !Files.data(Files.text(path)).nil?
        end
      end
    end
  end
end
