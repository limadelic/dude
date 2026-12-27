require 'json'
require_relative 'disk'
require_relative '../../job/find'

module Dude
  module Dudes
    module Resume
      class JobState
        def initialize(session, disk: Disk.new, finder: Job::Find)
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
          @finder.new('sessionId', @session).call ||
            @finder.new('resumeSessionId', @session).call
        end

        def own_path
          "#{Dir.home}/.claude/jobs/#{@session[0, 8]}/state.json"
        end

        def read_job(path)
          path && JSON.parse(@disk.read(path))
        rescue JSON::ParserError, SystemCallError
          nil
        end

        def parsed?(path)
          JSON.parse(@disk.read(path))
          true
        rescue JSON::ParserError, SystemCallError
          false
        end
      end
    end
  end
end
