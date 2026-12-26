module Dude
  module Guide
    class Reject < StandardError
      attr_reader :status, :headers

      def initialize(status, text = '', headers = {})
        @status = status
        @headers = headers
        super(text)
      end
    end
  end
end
