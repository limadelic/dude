require_relative 'claude'
require_relative 'job_id'
require_relative 'job_row'
require_relative 'parked'
require_relative 'resume_flags'
require_relative 'restore'
require_relative 'transcript_file'
require_relative 'unpark'
require_relative '../loops/agents'

module Dude
  module Dudes
    class Wake
      def initialize(name, session, folder, parked = Parked.new, registry = nil)
        @name = name
        @session = session
        @folder = folder
        @parked = parked
        @registry = registry
      end

      def call
        live = live_row
        return on_already(live) if live

        row = stopped
        return respawn(row) if row

        Unpark.new(@name, @parked, @folder, @registry).call || resume
      end

      private

      def on_already(row)
        Restore.new(@name, row['id'], @parked).call
        false
      end

      def live_row
        agents.rows.find { |row| row['name'] == @name } ||
          JobRow.find(agents.rows, @session, @name)
      end

      def stopped
        rows = agents.rows('--all').select { |row| row['id'] }
        JobRow.find(rows, @session, @name) || by_name(rows)
      end

      def by_name(rows)
        found = rows.select { |row| row['name'] == @name }
        return found.first if found.size < 2

        ids = found.map { |row| row['id'] }.join(', ')
        raise Claude::Failed, "#{found.size} sessions: #{ids}"
      end

      def respawn(row)
        Claude.start('respawn', row['id'], chdir: row['cwd'])
        row['id']
      end

      def resume
        raise Claude::Failed, 'no folder' unless @folder

        folder = File.expand_path(@folder)
        check_transcript
        JobId.launch(
          '--bg', '--name', @name, '--resume', @session,
          *ResumeFlags.flags(@name, registry, @session), chdir: folder
        )
      end

      def check_transcript
        return if TranscriptFile.new(@session).exist?

        raise Claude::Failed, "no transcript #{@session}"
      end

      def agents = Loops::Agents.new

      def registry = @registry ||= ResumeFlags.default_registry
    end
  end
end
