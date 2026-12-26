require 'securerandom'
require_relative 'feed'
require_relative 'run'

module Dude
  module Guide
    class Asked < Run
      include Feed

      attr_reader :id

      def initialize(words, size)
        @id = SecureRandom.urlsafe_base64(16)
        super(words, size, {})
      end

      private

      def set(size)
        @keys.winsize = size
      end

      def grace = 5
    end
  end
end
