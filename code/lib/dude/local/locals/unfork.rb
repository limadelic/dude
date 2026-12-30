require_relative '../resolver'
require_relative '../../files'
require_relative '../../dudes/moves/bak'

module Dude
  module Local
    module Locals
      class Unfork
        Resolver = Dude::Local::Resolver
        Bak = Dudes::Moves::Bak

        def initialize(parent, fork, home)
          @parent = parent
          @fork = fork
          @home = home
        end

        def aside
          Bak.aside(own) if local?
        end

        def move
          Files.mv(local, own) if local?
        end

        private

        def local? = Files.exist?(local)

        def local = Resolver.fork_path(@parent, @fork)

        def own = File.join(@home, 'CLAUDE.local.md')
      end
    end
  end
end
