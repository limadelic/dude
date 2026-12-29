require_relative '../transcript/request_counter'

module Dude
  module StatusLine
    class Requests
      RequestCounter = Transcript::RequestCounter

      attr_reader :state

      def initialize(session, state = {})
        @path = session['transcript_path']
        @state = state.is_a?(Hash) ? state : {}
      end

      def tick
        @state = RequestCounter.new.advance(@path, @state)
        counts
      end

      def counts
        counts = @state['counts']
        counts.is_a?(Hash) ? counts : {}
      end
    end
  end
end
