require_relative 'disk'
require_relative '../../env'
require_relative '../../files'
require_relative '../../job/find'

module Dude
  module Dudes
    module Resume
      class JobState
        def initialize(session, disk: Disk.new, finder: Job.find_class)
          @session = session
          @disk = disk
          @finder = finder
        end

        def broken?
          return false if job_path

          @disk.file?(own_path) && !parsed?(own_path)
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
          Files.data(path && @disk.read(path))
        end

        def parsed?(path)
          !Files.data(@disk.read(path)).nil?
        end
      end
    end
  end
end
