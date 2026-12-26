require 'openssl'
require 'securerandom'

module Dude
  module Guide
    class Pass
      attr_reader :token

      def initialize(port)
        @name = "dude_guide_#{port}"
        @token = SecureRandom.urlsafe_base64(32)
        @secret = SecureRandom.urlsafe_base64(32)
        @gate = Mutex.new
      end

      def swap(given)
        @gate.synchronize do
          next unless @token && same?(given.to_s, @token)

          @token = nil
          "#{@name}=#{@secret}; HttpOnly; SameSite=Strict; Path=/"
        end
      end

      def holds?(cookies)
        given = cookies.to_s.split(/;\s*/).map { |pair| pair.split('=', 2) }
        same?(given.to_h { |name, value| [name, value] }[@name].to_s, @secret)
      end

      private

      def same?(given, secret)
        given.bytesize == secret.bytesize &&
          OpenSSL.fixed_length_secure_compare(given, secret)
      end
    end
  end
end
