require_relative '../eli'

module Dude
  module Silo
    class Eli
      OK = 'ok eli'
      PROFILE = 'local'
      ERROR = 'eli: '

      def self.rules
        text(Dude::Eli.rules(PROFILE))
      end

      def self.text(lines)
        return "bad #{lines.first}" if lines.first.to_s.start_with?(ERROR)

        lines.join("\n")
      end

      def initialize(path)
        @path = path
      end

      def call
        lines = Dude::Eli.check(PROFILE, @path)
        return OK if lines.empty?

        self.class.text(lines)
      end

      def hits
        lines = Dude::Eli.check(PROFILE, @path)
        lines.reject { |line| line.start_with?(ERROR) }
      end
    end
  end
end
