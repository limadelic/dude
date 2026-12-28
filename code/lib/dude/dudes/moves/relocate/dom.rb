require_relative '../../home'
require_relative '../mv_names'
require_relative '../../../terminal'
require_relative '../../../files'

module Dude
  module Dudes
    module Moves
      module Relocate
        class Dom
          def self.move(dude, dom)
            home = MvNames.home_of(dude.name)
            new(dude.name, dude.dom, dom, home, Files).call
          end

          def initialize(name, old, new, home, files)
            @name = name
            @old = old
            @new = new
            @home = home
            @files = files
          end

          def call
            return unless @home && @files.file?(path)

            text = @files.binread(path)
            rewrite(text) if text.start_with?(line(@old))
          rescue SystemCallError
            Terminal.puts "left: #{path}"
          end

          private

          def rewrite(text)
            @files.binwrite(path, line(@new) + text.delete_prefix(line(@old)))
          end

          def path = File.join(@home, 'CLAUDE.md')

          def line(dom) = Home.files(@name, dom)['CLAUDE.md'].b
        end
      end
    end
  end
end
