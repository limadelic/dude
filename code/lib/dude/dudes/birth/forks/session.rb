require_relative '../../../env'
require_relative '../../../claude/cli'
require_relative 'launch'
require_relative 'fresh_jobs'
require_relative '../../sleep/run/resume_flags'
require_relative '../start_folder'
require_relative '../transcript_wait'

module Dude
  module Dudes
    module Birth
      module Forks
        class Session
          ResumeFlags = Sleep::Run::ResumeFlags
          include Birth
          Failed = Claude::Failure::Failed

          def initialize(name, dude, registry)
            @name = name
            @dude = dude
            @registry = registry
            @jobs = FreshJobs.new(name, FreshJobs.ids)
          end

          def start
            registry = ResumeFlags.loaded
            id = Launch.new(@name, folder, @dude, registry).call
            fail_same if id == @dude.id
            id
          end

          def wait(id)
            return if TranscriptWait.new(id).call

            raise Failed, 'the session did not start'
          end

          def drop = @jobs.drop

          private

          def folder
            home = StartFolder.of(@dude.name, @dude.dom, @registry)
            raise Failed, 'no folder' unless home

            Env.expand(home)
          end

          def fail_same
            raise Failed, "#{@name} got no own session"
          end
        end
      end
    end
  end
end
