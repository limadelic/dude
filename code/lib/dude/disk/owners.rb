require_relative '../files'
require_relative '../job/find'
require_relative '../job/state'

module Dude
  module Disk
    class Owners
      ID = 8

      def initialize(dudes, files: Files)
        @dudes = dudes
        @files = files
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
          Dude::Job::Find.among(@jobs[path], row['id'].to_s)
        end
      end

      def read(path)
        state = Dude::Job::State.read("#{path}/state.json", files: @files)
        [state.slice('sessionId', 'resumeSessionId').transform_keys(&:to_sym)]
      rescue JSON::ParserError, SystemCallError
        []
      end
    end
  end
end
