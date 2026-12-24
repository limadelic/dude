module Dude
  module Silo
    module JobRow
      def self.find(rows, session)
        return unless session

        rows.find { |row| row['sessionId'] == session } ||
          rows.find { |row| row['id'] == session[0, 8] }
      end
    end
  end
end
