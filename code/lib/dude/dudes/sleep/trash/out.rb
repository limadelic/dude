require_relative '../../../env'
require_relative '../../../files'
require_relative 'rows'

module Dude
  module Dudes
    module Sleep
      class Trash
        class Out
          Rows = Trash::Rows

          def initialize(name, id, roster, off, home)
            @name = name
            @id = id
            @roster = roster
            @off = off
            @home = home
          end

          def put
            Files.mv(folder, Files.mktmpdir) if Files.exist?(folder)
            Files.mkdir_p(folder, mode: 0o700)
            Files.save(File.join(folder, 'row.json'), row)
            Files.mv(@home, File.join(folder, 'home')) if moved_home?
          end

          private

          def moved_home? = @home && Files.exist?(@home)

          def folder = Rows.new.folder(@id || @name)

          def row = { 'name' => @name, 'roster' => @roster, 'off' => @off }
        end
      end
    end
  end
end
