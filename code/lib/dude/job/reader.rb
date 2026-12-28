require 'json'
require_relative '../env'
require_relative '../files'

module Dude
  module Job
    def self.reader(...) = Reader.new(...)

    class Reader
      def call
        states.sort_by { |_, state| age(state) }.reverse
          .map { |path, state| job(File.dirname(path), state) }
      end

      private

      def states
        Files.glob("#{Env.claude}/jobs/*/state.json")
          .to_h { |path| [path, read(path)] }.compact
      end

      def age(state)
        [state['state'] == 'stopped' ? 0 : 1, state['createdAt'].to_s]
      end

      def read(path)
        JSON.parse(Files.read(path))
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
