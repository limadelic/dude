require_relative 'claude'
require_relative '../loops/agents'

module Dude
  module Silo
    class Wake
      def initialize(session, folder)
        @session = session
        @folder = folder
      end

      def call
        return if live?

        row = stopped
        row ? respawn(row) : resume
      end

      private

      def live?
        agents.rows.any? { |row| mine?(row) }
      end

      def stopped
        agents.rows('--all').find { |row| mine?(row) && row['id'] }
      end

      def mine?(row)
        row['sessionId'] == @session
      end

      def agents
        Loops::Agents.new
      end

      def respawn(row)
        Claude.run('respawn', row['id'], chdir: row['cwd'])
      end

      def resume
        raise Claude::Failed, 'no folder' unless @folder

        folder = File.expand_path(@folder)
        Claude.run('--bg', '--resume', @session, chdir: folder)
      end
    end
  end
end
