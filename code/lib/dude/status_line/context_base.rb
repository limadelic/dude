require_relative 'status_file'

module Dude
  module StatusLine
    class ContextBase
      def initialize(session, context_percentage)
        @session = session
        @context_percentage = context_percentage
      end

      def tick
        status = StatusFile.load(StatusFile.home)
        bases = status['base'].is_a?(Hash) ? status['base'] : {}
        return bases[session_id] if kept?(bases)
        return 0 if @context_percentage.zero?

        store(status, bases)
      end

      def peek
        bases = StatusFile.load(StatusFile.home)['base']
        bases.is_a?(Hash) ? bases.fetch(session_id, 0) : 0
      end

      private

      def kept?(bases)
        return false unless bases.key?(session_id)

        @context_percentage.zero? || bases[session_id] <= @context_percentage
      end

      def store(status, bases)
        StatusFile.save(
          StatusFile.home,
          status.merge('base' => bases.merge(session_id => @context_percentage))
        )
        @context_percentage
      end

      def session_id
        @session['session_id']
      end
    end
  end
end
