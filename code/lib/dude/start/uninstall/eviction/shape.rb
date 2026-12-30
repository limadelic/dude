require_relative '../../../dudes/parentage'
require_relative '../../../files'
require_relative '../../../dudes/place'
require_relative '../own_text'

module Dude
  module Start
    class Uninstall
      class Eviction
        class Shape
          Place = Dude::Dudes::Place
          Parentage = Dude::Dudes::Parentage

          def initialize(texts = OwnText)
            @texts = texts
          end

          def reason(name, home, rows)
            return 'no home in the roster' if home.empty?
            return 'not a .claude/dudes home' unless made?(name, home)
            return 'a link, not a folder' if Files.symlink?(home)
            return 'not a folder' unless Files.directory?(home)

            'has your own text' unless own?(name, home, rows)
          end

          private

          def made?(name, home)
            root = File.dirname(home, 3)
            Place.make(root, name) == home
          end

          def own?(name, home, rows)
            dom = Parentage.new(rows).dom(name)
            @texts.new(home, name, dom).dude?
          end
        end
      end
    end
  end
end
