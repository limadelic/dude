require_relative '../local/resolver'
require_relative '../local/session'
require_relative '../dudes/parentage'

module Dude
  module Helpers
    class CallerLocal
      def initialize(registry)
        @registry = registry
      end

      def name = @name ||= Local.the_session.current.name

      def row? = @registry.roster[name]

      def dom = @registry.parentage.dom(name)

      def path = row? && Local.the_resolver.path_of(name)
    end
  end
end
