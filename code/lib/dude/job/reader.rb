require 'json'

module Dude
  module Job
    class Reader
      def call
        Dir.glob("#{Dir.home}/.claude/jobs/*/state.json").filter_map do |path|
          state = read(path)
          job(File.dirname(path), state) if state
        end
      end

      private

      def read(path)
        JSON.parse(File.read(path))
      rescue JSON::ParserError
        nil
      end

      def job(dir, state)
        {
          dir: dir, cwd: state['cwd'], name: state['name'],
          createdAt: state['createdAt'], color: state['color'],
          sessionId: state['sessionId'],
          resumeSessionId: state['resumeSessionId']
        }
      end
    end
  end
end
