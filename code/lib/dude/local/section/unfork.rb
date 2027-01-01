require_relative '../resolver'
require_relative '../folder'
require_relative '../../files'
require_relative '../../dudes/moves/bak'
require_relative '../../dudes/parentage'
require_relative 'title'

module Dude
  module Local
    module Section
      class Unfork
        Resolver = Dude::Local::Resolver
        Folder = Dude::Local::Folder
        Bak = Dudes::Moves::Bak
        MARK = Dudes::Parentage::MARK

        def initialize(parent, fork, home, name)
          @parent = parent
          @fork = fork
          @home = home
          @name = name
        end

        def aside
          Bak.aside(own) if local?
        end

        def move
          return unless local?

          Title.new(local, old_name, @name).call
          Files.mv(local, own)
        end

        private

        def old_name = "#{@parent}#{MARK}#{@fork}"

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
