require_relative '../local/session'

module Dude
  module Dudes
    def self.address = Address

    class Address
      REF = / \[[^\]]*\]\z/

      def self.call(to) = new(to, Dude::Local::Session.home).call

      def initialize(to, claude)
        @to = to
        @claude = claude
      end

      def call
        row = find
        row ? name_of(row) : @to.sub(REF, '')
      end

      private

      def find
        Dude::Local::Session.new(nil, @claude).rows.find { |row| match?(row) }
      end

      def match?(row)
        keys = [row['messagingSocketPath'], row['sessionId']]
        keys.include?(@to) || prefix?(row)
      end

      def prefix?(row)
        @to.size == 8 && row['sessionId'].to_s.start_with?(@to)
      end

      def name_of(row)
        Dude::Local::Session.new(row['sessionId'], @claude).name || @to
      end
    end
  end
end
