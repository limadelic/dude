require_relative '../../../files'
require_relative '../../birth/forks/local_path'

module Dude
  module Dudes
    module Moves
      class Trash
        class ForkLocal
          LocalPath = Dudes::Birth::Forks::LocalPath
          ROOT = 'CLAUDE.local.md'

          def initialize(home)
            @home = home
          end

          def take(fork, trash)
            from = LocalPath.path(@home, fork)
            return unless Files.exist?(from)

            Files.mv(from, File.join(trash, ROOT))
          end

          def give(name, trash)
            from = File.join(trash, ROOT)
            return unless Files.exist?(from)

            Files.mkdir_p(@home)
            aside(name)
            Files.mv(from, LocalPath.path(@home, name))
          end

          private

          def aside(name)
            to = LocalPath.path(@home, name)
            Files.mv(to, Files.mktmpdir) if Files.exist?(to)
          end
        end
      end
    end
  end
end
