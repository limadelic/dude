require_relative '../env'
require_relative '../files'
require_relative 'resolver'
require_relative 'location'
require_relative '../claude/session'
require_relative '../dudes/parentage'

module Dude
  module Local
    class CallerLocal
      MARK = Dudes::Parentage::MARK
      Session = Claude::Session
      include Local

      Root = Resolver::ROOT

      def initialize(registry)
        @registry = registry
      end

      def name = @name ||= dude_name

      def dude_name
        session = Session.current.name
        session if listed?(session)
      end

      def row? = @registry.roster[name]

      def dom = @registry.parentage.dom(Session.current.name)

      def path
        return nearest unless name

        row? && Resolver.path_of(name)
      end

      private

      def listed?(session)
        @registry.roster[session] || @registry.roster[parent_of(session)]
      end

      def parent_of(session) = session.to_s.split(MARK).first

      def nearest
        Location.new(Env.here).ancestors.reverse
          .reject { |dir| dir == '/' }
          .map { |dir| File.join(dir, Root) }
          .find { |file| Files.file?(file) }
      end
    end
  end
end
