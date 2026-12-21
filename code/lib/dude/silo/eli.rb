require_relative '../eli'

module Dude
  module Silo
    class Eli
      OK = 'ok eli'
      PROFILE = 'local'
      ERROR = 'eli: '

      def self.text(lines)
        return "bad #{lines.first}" if lines.first.to_s.start_with?(ERROR)

        lines.join("\n")
      end

      def initialize(path)
        @path = path
      end

      def call
        return OK if checked.empty?

        self.class.text(checked)
      end

      private

      def checked = @checked ||= Dude::Eli.check(PROFILE, @path)
    end
  end
end
