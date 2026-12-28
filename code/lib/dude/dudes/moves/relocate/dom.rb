require_relative '../../home'
require_relative '../mv_names'
require_relative '../../../terminal'
require_relative '../../../files'

module Dude
  module Dudes
    def self.dom(...) = Moves.dom(...)

    module Moves
      def self.dom(...) = Relocate.dom(...)

      module Relocate
        def self.dom = Dom

        class Dom
          def self.move(dude, dom)
            home = MvNames.home_of(dude.name)
            new(dude.name, dude.dom, dom, home).call
          end

          def initialize(name, old, new, home)
            @name = name
            @old = old
            @new = new
            @home = home
          end

          def call
            return unless @home && Files.file?(path)

            text = Files.binread(path)
            rewrite(text) if text.start_with?(line(@old))
          rescue SystemCallError
            Terminal.puts "left: #{path}"
          end

          private

          def rewrite(text)
            Files.binwrite(path, line(@new) + text.delete_prefix(line(@old)))
          end

          def path = File.join(@home, 'CLAUDE.md')

          def line(dom) = Home.files(@name, dom)['CLAUDE.md'].b
        end
      end
    end
  end
end
