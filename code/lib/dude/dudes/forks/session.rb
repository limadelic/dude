require_relative '../claude'
require_relative 'start'
require_relative '../fresh_jobs'
require_relative '../resume_flags'
require_relative '../birth/start_folder'
require_relative '../birth/transcript_wait'

module Dude
  module Dudes
    module Forks
      class Session
        def initialize(name, dude, registry)
          @name = name
          @dude = dude
          @registry = registry
          @jobs = FreshJobs.new(name, FreshJobs.ids)
        end

        def start
          registry = ResumeFlags.loaded
          id = Start.new(@name, folder, @dude, registry).call
          fail_same if id == @dude.id
          id
        end

        def wait(id)
          return if Birth.log_wait(id).call

          raise Claude.failed, 'the session did not start'
        end

        def drop = @jobs.drop

        private

        def folder
          home = Birth.start_folder.of(@dude.name, @dude.dom, @registry)
          raise Claude.failed, 'no folder' unless home

          File.expand_path(home)
        end

        def fail_same
          raise Claude.failed, "#{@name} got no own session"
        end
      end
    end
  end
end
