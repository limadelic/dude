require_relative '../../home'
require_relative '../mv_names'

module Dude
  module Dudes
    module Moves
      module Relocate
        class Dom
          def self.move(dude, dom)
            new(dude.name, dude.dom, dom, MvNames.home_of(dude.name)).call
          end

          def initialize(name, old, new, home)
            @name = name
            @old = old
            @new = new
            @home = home
          end

          def call
            return unless @home && File.file?(path)

            text = File.binread(path)
            rewrite(text) if text.start_with?(line(@old))
          rescue SystemCallError
            puts "left: #{path}"
          end

          private

          def rewrite(text)
            File.binwrite(path, line(@new) + text.delete_prefix(line(@old)))
          end

          def path = File.join(@home, 'CLAUDE.md')

          def line(dom) = Home.files(@name, dom)['CLAUDE.md'].b
        end
      end
    end
  end
end
