require 'openssl'
require 'securerandom'

module Dude
  module Guide
    class Question
      LIFE = 60
      CLOCK = -> { Process.clock_gettime(Process::CLOCK_MONOTONIC) }

      def initialize(clock = CLOCK)
        @clock = clock
      end

      def ask(line, text)
        code = SecureRandom.urlsafe_base64(32)
        @asked = { code:, line:, text:, start: @clock.call }
        code
      end

      def take(line, code)
        return unless @asked && code
        return unless OpenSSL.secure_compare(code, @asked[:code])

        asked, @asked = @asked
        asked[:text] if asked[:line] == line && fresh?(asked)
      end

      private

      def fresh?(asked) = @clock.call - asked[:start] <= LIFE
    end
  end
end
