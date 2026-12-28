require 'json'
require_relative '../env'
require_relative '../files'

module Dude
  module Local
    def self.session(...) = Session.new(...)
    def self.the_session = Session

    class Session
      def self.home = Env.claude

      def self.current = new(Env.session, home)

      def initialize(id, claude)
        @id = id.to_s
        @claude = claude
      end

      def name
        session_name || job_name
      end

      def live? = !session_row.nil?

      def rows
        paths = Files.glob("#{@claude}/sessions/*.json")
        paths.map { |path| read(path) }.compact
      end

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
        rows.find { |row| row['sessionId'] == @id }
      end

      def job_state
        read("#{@claude}/jobs/#{@id[0, 8]}/state.json")
      end

      def read(path)
        row = JSON.parse(Files.read(path))
        row if row.is_a?(Hash)
      rescue JSON::ParserError, SystemCallError
        nil
      end
    end
  end
end
