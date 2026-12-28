require_relative '../../files'

module Dude
  module Dudes
    def self.lock(...) = Roster.lock(...)

    class Roster
      def self.lock(...) = Lock.new(...)

      class Lock
        def initialize(path)
          @dir = File.dirname(path)
        end

        def hold
          Files.mkdir_p(@dir)
          folder = Files.open(@dir)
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
