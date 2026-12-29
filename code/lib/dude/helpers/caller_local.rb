require_relative '../local/resolver'
require_relative '../local/session'
require_relative '../dudes/parentage'

module Dude
  module Helpers
    class CallerLocal
      include Local

      def initialize(registry)
        @registry = registry
      end

      def name = @name ||= Session.current.name

      def row? = @registry.roster[name]

      def dom = @registry.parentage.dom(name)

      def path = row? && Resolver.path_of(name)
    end
  end
end
