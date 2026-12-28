require_relative '../../files'
require_relative '../mover'

module Dude
  class Uninstall
    class Dudes
      class Disk
        def initialize(home, folder, mover = Mover, files = Files)
          @top = File.join(home, 'dudes')
          @folder = folder
          @mover = mover
          @files = files
        end

        def linked? = @files.symlink?(@top)

        def absent?(home)
          !home.empty? && !@files.exist?(home) && !@files.symlink?(home)
        end

        def move(name, home)
          @mover.move(home, File.join(@folder, 'dudes', name))
        end

        def tidy
          @files.rmdir(@top) if @files.directory?(@top) && @files.empty?(@top)
        end
      end
    end
  end
end
