require_relative '../birth/start'
require_relative 'job_state'
require_relative 'transcript_mode'

module Dude
  module Dudes
    module Resume
      def self.skip_flag(...) = SkipFlag.new(...)

      class SkipFlag
        MODE = '--permission-mode'
        BYPASS = 'bypassPermissions'

        def initialize(session, job: JobState.new(session),
          log: TranscriptMode.new(session))
          @session = session
          @job = job
          @log = log
        end

        def call
          skip? ? [Birth::Start::SKIP] : []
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
          flags.include?(Birth::Start::SKIP) || bypass?(flags)
        end

        def bypass?(flags)
          flags.include?("#{MODE}=#{BYPASS}") ||
            flags.each_cons(2).include?([MODE, BYPASS])
        end
      end
    end
  end
end
