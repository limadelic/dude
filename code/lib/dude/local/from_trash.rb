require_relative '../files'
require_relative '../dudes/home'
require_relative '../dudes/moves/trash/rows'
require_relative '../dudes/moves/trash/stay'

module Dude
  module Local
    class FromTrash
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
