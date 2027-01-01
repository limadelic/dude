require_relative '../../files'
require_relative '../../dudes/parentage'
require_relative '../../dudes/moves/bak'
require_relative '../../dudes/birth/forks/local_path'
require_relative 'title'

module Dude
  module Local
    module Section
      class MovedFork
        MARK = Dudes::Parentage::MARK
        Bak = Dudes::Moves::Bak
        LocalPath = Dudes::Birth::Forks::LocalPath

        def self.last_fork(name) = name.split(MARK, 2).last

        def initialize(home, old, new)
          @home = home
          @old = old
          @new = new
        end

        def call
          return unless [@old, @new].all? { |name| name.include?(MARK) }

          move_local if last_fork(@old) != last_fork(@new)
          Title.new(local_of(@new), @old, @new).call
        end

        private

        def move_local
          return unless Files.exist?(local_of(@old))

          Bak.aside(local_of(@new))
          Files.mv(local_of(@old), local_of(@new))
        end

        def local_of(name) = LocalPath.path(@home, last_fork(name))

        def last_fork(name) = self.class.last_fork(name)
      end
    end
  end
end
