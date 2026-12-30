require_relative '../../../files'
require_relative '../git_check'
require_relative '../mover'

module Dude
  module Start
    class Uninstall
      class Steps
        class Parked
          def initialize(
            home, folder, names, mover = Mover, git = GitCheck.new
          )
            @dude, @folder, @names = File.join(home, 'dude'), folder, names
            @mover, @git = mover, git
          end

          def run
            notes = gone? && !off_moved? ? ['dude/off.json (cannot move)'] : []
            notes + sessions
          end

          private

          def gone?
            data = read
            data.is_a?(Hash) && !data.empty? &&
              data.keys.all? { @names.include?(_1) } && !tracked?
          end

          def tracked? = @git.tracked?(off_json)

          def read
            Files.data(Files.text(off_json, encoding: 'UTF-8'))
          end

          def off_json = File.join(@dude, 'off.json')

          def off_moved?
            @mover.move(off_json, File.join(@folder, 'dude/off.json'))
          end

          def off = File.join(@dude, 'off')

          def sessions
            return [] unless real?(off)

            Files.children(off).each { remove(File.join(off, _1)) }
            names = Files.children(off).sort
            remove(off)
            names.map { "dude/off/#{_1} (session files)" }
          end

          def real?(dir) = Files.directory?(dir) && !Files.symlink?(dir)

          def remove(dir)
            Files.rmdir(dir) if real?(dir) && Files.empty?(dir)
          end
        end
      end
    end
  end
end
