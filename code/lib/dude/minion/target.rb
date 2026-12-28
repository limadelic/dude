module Dude
  class Minion
    class Target
      def initialize(asked, session, roster, parked)
        @asked = asked
        @session = session
        @roster = roster
        @parked = parked
      end

      def name
        found = @session.name
        return unless found

        found if @asked ? found == @asked : dude?(found)
      end

      private

      def dude?(name)
        name == 'dude' || known?(name) || @parked.read.key?(name)
      end

      def known?(name)
        @roster.load
        @roster.known.include?(name)
      end
    end
  end
end
