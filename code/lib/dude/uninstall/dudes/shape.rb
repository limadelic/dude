require_relative '../../dudes/parentage'
require_relative '../../homes'
require_relative '../own_text'

module Dude
  class Uninstall
    class Dudes
      class Shape
        def initialize(files = File, texts = OwnText)
          @files = files
          @texts = texts
        end

        def reason(name, home, rows)
          return 'no home in the roster' if home.empty?
          return 'not a .claude/dudes home' unless made?(name, home)
          return 'a link, not a folder' if @files.symlink?(home)
          return 'not a folder' unless @files.directory?(home)

          'has your own text' unless own?(name, home, rows)
        end

        private

        def made?(name, home)
          root = File.dirname(home, 3)
          Homes.make(root, name) == home
        end

        def own?(name, home, rows)
          dom = Dude::Dudes::Parentage.new(rows).dom(name)
          @texts.new(home, name, dom).dude?
        end
      end
    end
  end
end
