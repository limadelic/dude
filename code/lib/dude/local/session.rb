require 'json'

module Dude
  module Local
    class Session
      def self.home = "#{Dir.home}/.claude"

      def self.current = new(ENV['CLAUDE_CODE_SESSION_ID'], home)

      def initialize(id, claude)
        @id = id.to_s
        @claude = claude
      end

      def name
        session_name || job_name
      end

      def live? = !session_row.nil?

      private

      def session_name
        row = session_row
        row && row['name']
      end

      def job_name
        row = job_state
        row && (row['name'] || flag_name(row))
      end

      def flag_name(row)
        flags = Array(row['respawnFlags'])
        index = flags.index('--name')
        flags[index + 1] if index
      end

      def session_row
        Dir.glob("#{@claude}/sessions/*.json")
          .map { |path| read(path) }
          .find { |row| row && row['sessionId'] == @id }
      end

      def job_state
        read("#{@claude}/jobs/#{@id[0, 8]}/state.json")
      end

      def read(path)
        row = JSON.parse(File.read(path))
        row if row.is_a?(Hash)
      rescue JSON::ParserError, SystemCallError
        nil
      end
    end
  end
end
