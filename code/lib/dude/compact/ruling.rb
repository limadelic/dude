module Dude
  class Compact
    class Ruling
      DATE = /\A([A-Z][a-z]{2} \d{1,2}) /

      def self.lines(asks, learned)
        asks.map { |uuid, row| line(row, learned.dig(uuid.to_s, 'text')) }
      end

      def self.line(row, text)
        date = row.to_s[DATE, 1]
        return if date.nil? || text.to_s.empty?

        "- the human, #{date}: \"#{text}\""
      end
    end
  end
end
