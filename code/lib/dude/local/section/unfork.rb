require_relative '../resolver'
require_relative '../folder'
require_relative '../../files'
require_relative '../../dudes/moves/bak'

module Dude
  module Local
    module Section
      class Unfork
        Resolver = Dude::Local::Resolver
        Folder = Dude::Local::Folder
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

        def local? = local && Files.exist?(local)

        def local
          folder = Folder.new(@parent, known: true).path
          Resolver.fork_path(folder, @fork) if folder
        end

        def own = File.join(@home, 'CLAUDE.local.md')
      end
    end
  end
end
