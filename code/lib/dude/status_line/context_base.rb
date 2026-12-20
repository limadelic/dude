require_relative 'context_percentage'
require_relative 'context_base_cache'

module Dude
  module StatusLine
    class ContextBase
      def initialize(session)
        @session = session
      end

      def percentage
        cache.base(session_id) || first_base
      end

      private

      def first_base
        usage = ContextPercentage.new(@session).value
        cache.store(session_id, usage)
        usage
      end

      def cache
        @cache ||= ContextBaseCache.new
      end

      def session_id
        @session['session_id']
      end
    end
  end
end
