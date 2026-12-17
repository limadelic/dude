require 'json'

module Dude
  module Local
    class Session
      def initialize(id, claude)
        @id = id.to_s
        @claude = claude
      end

      def name
        row = session_row || job_state
        row && row['name']
      end

      private

      def session_row
        Dir.glob("#{@claude}/sessions/*.json")
          .map { |path| read(path) }
          .find { |row| row && row['sessionId'] == @id }
      end

      def job_state
        read("#{@claude}/jobs/#{@id[0, 8]}/state.json")
      end

      def read(path)
        JSON.parse(File.read(path))
      rescue JSON::ParserError, Errno::ENOENT
        nil
      end
    end
  end
end
