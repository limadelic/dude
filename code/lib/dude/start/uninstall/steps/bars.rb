require 'pathname'
require_relative '../../../shell'
require_relative '../../../interface/bar/snapshot'
require_relative '../../../files'
require_relative '../mover'

module Dude
  module Start
    class Uninstall
      class Steps
        class Bars
          Bar = Interface::Bar
          Snapshot = Bar::Snapshot
          ID = Snapshot::ID
          Gone = Files::Gone

          SHAPES = [
            %w[input window], %w[input window log],
            Snapshot.snapshot({}, {}, {}, {}).keys
          ].map(&:sort).freeze
          FILE = /\A(.+)\.json(\.tmp\.\d+)?\z/

          def initialize(home, folder, mover: Mover)
            @dir, @folder = [home, folder].map { File.join(_1, 'dude', 'bars') }
            @mover = mover
          end

          def run
            return [] if Files.symlink?(@dir) || !Files.directory?(@dir)

            sweep
            []
          rescue SystemCallError
            ['dude/bars (cannot read)']
          end

          private

          def sweep
            tracked = git_names
            Files.children(@dir).each { move(_1, tracked) } if tracked
            Files.rmdir(@dir) if Files.empty?(@dir)
          end

          def move(name, tracked)
            from = File.join(@dir, name)
            return unless own?(name, from, tracked)

            @mover.move(from, File.join(@folder, name))
          end

          def own?(name, from, tracked)
            return false if tracked.include?(name) || !Files.lstat(from).file?

            ID.match?(name[FILE, 1]) && shape?(from)
          end

          def shape?(path)
            data = JSON.parse(Files.read(path))
            data.is_a?(Hash) && SHAPES.include?(data.keys.sort)
          rescue StandardError
            false
          end

          def git_names
            out, _err, status = Shell.capture3(
              'git', '-C', @dir, 'ls-files', '--', '.'
            )
            raise Gone, 'git' unless status
            return out.lines.map(&:chomp) if status.success?

            outside? ? [] : nil
          end

          def outside?
            Pathname.new(@dir).ascend
              .none? { Files.exist?(_1 + '.git') }
          end
        end
      end
    end
  end
end
