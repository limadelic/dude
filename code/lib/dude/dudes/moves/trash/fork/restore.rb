require_relative '../../../../files'
require_relative '../../../home'
require_relative '../rows'
require_relative '../stay'

module Dude
  module Dudes
    module Moves
      class Trash
        module Fork
          class Restore
            Home = Dudes::Home
            Rows = Dudes::Moves::Trash::Rows
            Stay = Dudes::Moves::Trash::Stay

            def initialize(name, home, path)
              @name, @home, @path = name, home, path
            end

            def call
              return if Home.taken?(@home) || Files.exist?(@path)

              folder = Rows.new.newest(@name)
              Stay.new(@name, @home, folder).call if folder
            end
          end
        end
      end
    end
  end
end
