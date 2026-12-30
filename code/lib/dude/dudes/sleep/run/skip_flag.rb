require_relative '../../birth/start'
require_relative '../../../claude/job/flags'
require_relative '../../../claude/transcript/mode'

module Dude
  module Dudes
    module Sleep
      module Run
        class SkipFlag
          Flags = Claude::Job::Flags
          Mode = Claude::Transcript::Mode
          SKIP = Birth::Start::SKIP
          MODE = '--permission-mode'
          BYPASS = 'bypassPermissions'

          def initialize(session, job: Flags.new(session),
            log: Mode.new(session))
            @session = session
            @job = job
            @log = log
          end

          def call
            skip? ? [SKIP] : []
          end

          private

          def skip?
            return false unless @session
            return false if @job.broken?

            flags = @job.flags
            return skip_words?(flags) if flags

            @log.mode == BYPASS
          end

          def skip_words?(flags)
            flags.include?(SKIP) || bypass?(flags)
          end

          def bypass?(flags)
            flags.include?("#{MODE}=#{BYPASS}") ||
              flags.each_cons(2).include?([MODE, BYPASS])
          end
        end
      end
    end
  end
end
