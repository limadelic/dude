require_relative 'claude'
require_relative '../loops/agents'

module Dude
  module Silo
    class Stop
      def initialize(session)
        @session = session
      end

      def call
        row = live
        Claude.run('stop', row['id']) if row
      end

      private

      def live
        Loops::Agents.new.rows.find { |row| row['sessionId'] == @session }
      end
    end
  end
end
