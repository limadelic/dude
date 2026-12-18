require 'json'

module Dude
  module Job
    class Reader
      def call
        Dir.glob("#{Dir.home}/.claude/jobs/*/state.json").map do |path|
          job(File.dirname(path), JSON.parse(File.read(path)))
        end
      end

      private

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
