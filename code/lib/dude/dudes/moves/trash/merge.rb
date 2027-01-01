require_relative '../../../files'
require_relative '../bak'

module Dude
  module Dudes
    module Moves
      class Trash
        class Merge
          Bak = Dudes::Moves::Bak

          def initialize(home, folder)
            @home, @folder = home, folder
          end

          def call
            return unless Files.exist?(@home)

            Files.entries(@home).each { move(_1) }
            Files.mv(@home, Files.mktmpdir)
          end

          private

          def move(file)
            to = File.join(@folder, 'home', file)
            Bak.aside(to)
            Files.mv(File.join(@home, file), to)
          end
        end
      end
    end
  end
end
