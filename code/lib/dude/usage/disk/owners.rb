require_relative '../../files'
require_relative '../../claude/job/find'

module Dude
  module Usage
    module Disk
      class Owners
        Find = Claude::Job::Find

        ID = 8

        def initialize(dudes)
          @dudes = dudes
          @jobs = Hash.new { |memo, path| memo[path] = read(path) }
        end

        def of(path)
          id = File.basename(path)
          return '-' if id.size < ID

          name, = @dudes.find { |_, row| row['id'].to_s.start_with?(id) }
          name, = by_session(path) unless name
          name || '-'
        end

        private

        def by_session(path)
          @dudes.find do |_, row|
            Find.among(@jobs[path], row['id'].to_s)
          end
        end

        def read(path)
          state = Files.data(Files.text("#{path}/state.json")) || {}
          [state.slice('sessionId', 'resumeSessionId').transform_keys(&:to_sym)]
        end
      end
    end
  end
end
