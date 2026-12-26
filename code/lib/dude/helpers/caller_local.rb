require_relative '../local/resolver'
require_relative '../local/session'
require_relative '../dudes/parentage'

module Dude
  module Helpers
    class CallerLocal
      def initialize(registry)
        @registry = registry
      end

      def name = @name ||= Dude::Local::Session.current.name

      def row? = @registry.roster[name]

      def dom = Dude::Dudes::Parentage.new(@registry.roster).dom(name)

      def path = row? && Dude::Local::Resolver.path_of(name)
    end
  end
end
