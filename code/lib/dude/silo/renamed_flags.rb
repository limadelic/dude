module Dude
  module Silo
    class RenamedFlags
      def initialize(new, homes, agents)
        @new = new
        @homes = homes
        @agents = agents
      end

      def call(flags)
        ['', *flags].each_cons(2).map do |previous, flag|
          renamed(previous, flag)
        end
      end

      def agent(name)
        @agents.fetch(name, name)
      end

      private

      def renamed(previous, flag)
        return @new if previous == '--name'
        return agent(flag) if previous == '--agent'
        return new_home(flag) if previous == '--add-dir'

        flag
      end

      def new_home(path)
        old = @homes.keys.find { |home| File.identical?(path, home) }
        old ? @homes[old] : path
      end
    end
  end
end
