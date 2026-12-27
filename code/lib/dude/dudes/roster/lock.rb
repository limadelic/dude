require 'fileutils'

module Dude
  module Dudes
    class Roster
      class Lock
        def initialize(path)
          @dir = File.dirname(path)
        end

        def hold
          FileUtils.mkdir_p(@dir)
          folder = File.open(@dir)
          locked(folder) { yield }
        ensure
          folder&.close
        end

        private

        def locked(folder)
          folder.flock(File::LOCK_EX)
          yield
        end
      end
    end
  end
end
