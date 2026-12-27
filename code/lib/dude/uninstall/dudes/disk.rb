require_relative '../mover'

module Dude
  class Uninstall
    class Dudes
      class Disk
        def initialize(home, folder, mover = Mover, files = File, dirs = Dir)
          @top = File.join(home, 'dudes')
          @folder = folder
          @mover = mover
          @files = files
          @dirs = dirs
        end

        def linked? = @files.symlink?(@top)

        def absent?(home)
          !home.empty? && !@files.exist?(home) && !@files.symlink?(home)
        end

        def move(name, home)
          @mover.move(home, File.join(@folder, 'dudes', name))
        end

        def tidy
          @dirs.rmdir(@top) if @dirs.exist?(@top) && @dirs.empty?(@top)
        end
      end
    end
  end
end
