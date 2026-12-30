require_relative '../../files'

module Dude
  module Start
    class Uninstall
      module Mover
        def self.move(from, to)
          Files.mkdir_p(File.dirname(to))
          Files.mv(from, to)
          true
        rescue SystemCallError
          false
        end
      end
    end
  end
end
