require 'json'
require_relative '../git_check'
require_relative '../mover'

module Dude
  class Uninstall
    class Steps
      class Parked
        def initialize(home, folder, names)
          @dude = File.join(home, 'dude')
          @folder = folder
          @names = names
          @git = GitCheck.new
        end

        def run
          notes = gone? && !off_json_moved? ? ['dude/off.json (cannot move)'] : []
          notes + sessions
        end

        private

        def gone?
          data = read
          data.is_a?(Hash) && !data.empty? &&
            data.keys.all? { @names.include?(_1) } && !@git.tracked?(off_json)
        end

        def read
          JSON.load_file(off_json)
        rescue JSON::ParserError, SystemCallError
          nil
        end

        def off_json = File.join(@dude, 'off.json')

        def off_json_moved?
          Mover.move(off_json, File.join(@folder, 'dude/off.json'))
        end

        def off = File.join(@dude, 'off')

        def sessions
          return [] unless real?(off)

          Dir.children(off).each { remove(File.join(off, _1)) }
          names = Dir.children(off).sort
          remove(off)
          names.map { "dude/off/#{_1} (session files)" }
        end

        def real?(dir) = File.directory?(dir) && !File.symlink?(dir)

        def remove(dir)
          Dir.rmdir(dir) if real?(dir) && Dir.empty?(dir)
        end
      end
    end
  end
end
