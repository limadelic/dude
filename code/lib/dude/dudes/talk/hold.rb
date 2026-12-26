require 'json'
require_relative '../sleep/run/row'

module Dude
  module Dudes
    module Talk
      class Hold
        BYPASS = 'bypassPermissions'
        SKIP = '--dangerously-skip-permissions'
        MODE = '--permission-mode'

        def initialize(name, out, rows)
          @name = name
          @out = out
          @rows = rows
        end

        def self.bypass?(out)
          new(nil, out, []).sender_mode == BYPASS
        end

        def self.first_line(text)
          text.lines.find { |line| !line.strip.empty? }.to_s
        end

        def held?
          sender = sender_mode
          job = state
          return false unless sender && job

          sender != BYPASS && bypass?(job)
        end

        def sender_mode
          parsed(self.class.first_line(@out))&.dig('permissionMode')
        end

        private

        def state
          jobs = Sleep::Run::Row.of(@rows, @name)
          id = jobs.first&.dig('id') if jobs.size == 1
          id && parsed(File.read("#{Dir.home}/.claude/jobs/#{id}/state.json"))
        rescue SystemCallError
          nil
        end

        def parsed(text)
          data = JSON.parse(text)
          data if data.is_a?(Hash)
        rescue JSON::ParserError
          nil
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
