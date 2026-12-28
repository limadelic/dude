require 'pathname'
require_relative '../../shell'
require_relative '../../status_line/bar_snapshot'
require_relative '../../files'
require_relative '../mover'

module Dude
  class Uninstall
    class Steps
      class Bars
        SHAPES = [
          %w[input window], %w[input window log],
          StatusLine::BarSnapshot.snapshot({}, {}, {}, {}).keys
        ].map(&:sort).freeze
        FILE = /\A(.+)\.json(\.tmp\.\d+)?\z/

        def initialize(
          home, folder, files: Files, shell: Shell, mover: Mover
        )
          @dir, @folder = [home, folder].map { File.join(_1, 'dude', 'bars') }
          @files, @shell, @mover = files, shell, mover
        end

        def run
          return [] if @files.symlink?(@dir) || !@files.directory?(@dir)

          sweep
          []
        rescue SystemCallError
          ['dude/bars (cannot read)']
        end

        private

        def sweep
          tracked = git_names
          @files.children(@dir).each { move(_1, tracked) } if tracked
          @files.rmdir(@dir) if @files.empty?(@dir)
        end

        def move(name, tracked)
          from = File.join(@dir, name)
          return unless own?(name, from, tracked)

          @mover.move(from, File.join(@folder, name))
        end

        def own?(name, from, tracked)
          return false if tracked.include?(name) || !@files.lstat(from).file?

          ours?(name[FILE, 1]) && shape?(from)
        end

        def ours?(id)
          StatusLine::BarSnapshot::ID.match?(id)
        end

        def shape?(path)
          data = JSON.parse(@files.read(path))
          data.is_a?(Hash) && SHAPES.include?(data.keys.sort)
        rescue StandardError
          false
        end

        def git_names
          out, _err, status = @shell.capture3(
            'git', '-C', @dir, 'ls-files', '--', '.'
          )
          return out.lines.map(&:chomp) if status.success?

          outside? ? [] : nil
        rescue Errno::ENOENT
          nil
        end

        def outside?
          Pathname.new(@dir).ascend
            .none? { @files.exist?(_1 + '.git') }
        end
      end
    end
  end
end
