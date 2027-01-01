require_relative '../resolver'
require_relative '../../files'
require_relative '../../dudes/moves/trash/rows'
require_relative '../../dudes/moves/trash/fork/local'
require_relative 'title'

module Dude
  module Local
    module Section
      class Fork
        Resolver = Dude::Local::Resolver
        Rows = Dude::Dudes::Moves::Trash::Rows
        ForkLocal = Dude::Dudes::Moves::Trash::Fork::Local
        ROOT = ForkLocal::ROOT

        def initialize(name)
          @name = name
        end

        def make
          path = Resolver.path_of(@name, known: true)
          return unless path && Files.directory?(File.dirname(path))
          return if Files.exist?(path) && !clear

          Files.write(path, Title.line(@name))
          @made = path
        end

        def drop
          return unless @made

          Files.mv(@made, Files.mktmpdir)
        end

        private

        def clear
          folder = Rows.new.newest(@name)
          return false unless folder && !Files.exist?(File.join(folder, ROOT))

          ForkLocal.new(@name).take(folder)
          true
        end
      end
    end
  end
end
