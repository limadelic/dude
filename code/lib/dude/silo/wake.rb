require_relative 'claude'
require_relative 'job_id'
require_relative 'parked'
require_relative 'transcript_file'
require_relative 'unpark'
require_relative '../loops/agents'

module Dude
  module Silo
    class Wake
      def initialize(name, session, folder, parked = Parked.new)
        @name = name
        @session = session
        @folder = folder
        @parked = parked
      end

      def call
        return on_already if live?

        row = stopped
        return respawn(row) if row

        Unpark.new(@name, @parked).call || resume
      end

      private

      def on_already
        @parked.forget(@name)
        false
      end

      def live?
        agents.rows.any? { |row| row['name'] == @name || by_id?(row) }
      end

      def stopped
        rows = agents.rows('--all').select { |row| row['id'] }
        rows.find { |row| by_id?(row) } || by_name(rows)
      end

      def by_id?(row)
        row['sessionId'] == @session || row['id'] == @session[0, 8]
      end

      def by_name(rows)
        found = rows.select { |row| row['name'] == @name }
        return found.first if found.size < 2

        ids = found.map { |row| row['id'] }.join(', ')
        raise Claude::Failed, "#{found.size} sessions: #{ids}"
      end

      def respawn(row)
        Claude.run('respawn', row['id'], chdir: row['cwd'])
        row['id']
      end

      def resume
        raise Claude::Failed, 'no folder' unless @folder

        folder = File.expand_path(@folder)
        check_transcript
        JobId.launch('--bg', '--resume', @session, chdir: folder)
      end

      def check_transcript
        return if TranscriptFile.new(@session).exist?

        raise Claude::Failed, "no transcript #{@session}"
      end

      def agents = Loops::Agents.new
    end
  end
end
