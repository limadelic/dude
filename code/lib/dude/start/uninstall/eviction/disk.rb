require_relative '../../../files'
require_relative '../mover'

module Dude
  module Start
    class Uninstall
      class Eviction
        class Disk
          def initialize(home, folder, mover = Mover)
            @top = File.join(home, 'dudes')
            @folder = folder
            @mover = mover
          end

          def linked? = Files.symlink?(@top)

          def absent?(home)
            !home.empty? && !Files.exist?(home) && !Files.symlink?(home)
          end

          def move(name, home)
            @mover.move(home, File.join(@folder, 'dudes', name))
          end

          def tidy
            Files.rmdir(@top) if Files.directory?(@top) && Files.empty?(@top)
          end
        end
      end
    end
  end
end
