require_relative '../../../../env'
require_relative '../../../../files'
require_relative '../../../home'
require_relative '../../bak'

module Dude
  module Dudes
    module Moves
      class Trash
        module Fork
          class Words
            Bak = Moves::Bak
            Home = Dudes::Home
            FILE = 'CLAUDE.md'

            def initialize(id, parent, name, dom, folder)
              @id = id
              @parent = parent
              @name = name
              @dom = dom
              @folder = folder
            end

            def aside
              Bak.aside(target) if own?
            end

            def move
              return unless own?

              Files.mv(source, target)
              retitle
            end

            private

            def own? = @id && Files.exist?(source)

            def retitle
              text = Files.binread(target).force_encoding('UTF-8')
              return unless text.valid_encoding?

              line = Home.files(@name, @dom)[FILE]
              Files.write(target, text.sub(first_line, line))
            end

            def first_line
              /\AYou are #{Regexp.escape(@parent)}(, a solo of [^\n]*)?\.\n/
            end

            def source = File.join(Env.forks, @id, FILE)
            def target = File.join(@folder, FILE)
          end
        end
      end
    end
  end
end
