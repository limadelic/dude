require_relative '../../env'
require_relative '../../files'
require_relative '../../claude/job/state_file'
require_relative '../sleep/run/row'

module Dude
  module Dudes
    module Talk
      class Hold
        Row = Sleep::Run::Row
        StateFile = Claude::Job::StateFile

        BYPASS = 'bypassPermissions'
        SKIP = '--dangerously-skip-permissions'
        MODE = '--permission-mode'

        def initialize(name, out, rows)
          @name = name
          @out = out
          @rows = rows
        end

        def self.bypass?(out)
          sender_mode(out) == BYPASS
        end

        def self.sender_mode(out)
          parsed(first_line(out))&.dig('permissionMode')
        end

        def self.first_line(text)
          text.lines.find { |line| !line.strip.empty? }.to_s
        end

        def self.parsed(text)
          data = Files.data(text)
          data if data.is_a?(Hash)
        end

        def held?
          sender = self.class.sender_mode(@out)
          job = state
          return false unless sender && job

          sender != BYPASS && bypass?(job)
        end

        private

        def state
          jobs = Row.of(@rows, @name)
          id = jobs.first.dig('id') if jobs.size == 1
          text = id && Files.text(StateFile.path(id))
          text && self.class.parsed(text)
        end

        def bypass?(job)
          flags = Array(job['respawnFlags']).map(&:to_s)
          flags.include?(SKIP) || flags.include?("#{MODE}=#{BYPASS}") ||
            flags.each_cons(2).include?([MODE, BYPASS])
        end
      end
    end
  end
end
