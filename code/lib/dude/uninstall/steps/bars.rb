require 'json'
require 'open3'
require 'pathname'
require_relative '../../status_line/bar_snapshot'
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

        def initialize(home, folder, files = File, dirs = Dir, shell = Open3)
          @dir = File.join(home, 'dude', 'bars')
          @folder = File.join(folder, 'dude', 'bars')
          @files = files
          @dirs = dirs
          @shell = shell
        end

        def run
          return [] if @files.symlink?(@dir) || !@dirs.exist?(@dir)

          sweep
          []
        rescue SystemCallError
          ['dude/bars (cannot read)']
        end

        private

        def sweep
          tracked = tracked_names
          @dirs.children(@dir).each { move(_1, tracked) } if tracked
          @dirs.rmdir(@dir) if @dirs.empty?(@dir)
        end

        def move(name, tracked)
          from = File.join(@dir, name)
          return unless own?(name, from, tracked)

          Mover.move(from, File.join(@folder, name))
        end

        def own?(name, from, tracked)
          return false if tracked.include?(name) || !@files.lstat(from).file?

          ours?(name[FILE, 1]) && shape?(from)
        end

        def ours?(id)
          id.is_a?(String) && StatusLine::BarSnapshot::ID.match?(id)
        end

        def shape?(path)
          data = JSON.parse(@files.read(path))
          data.is_a?(Hash) && SHAPES.include?(data.keys.sort)
        rescue StandardError
          false
        end

        def tracked_names
          out, _err, status = @shell.capture3(
            'git', '-C', @dir, 'ls-files', '--', '.'
          )
          return out.lines.map(&:chomp) if status.success?

          outside? ? [] : nil
        rescue Errno::ENOENT
          nil
        end

        def outside?
          Pathname.new(@dir).expand_path.ascend
            .none? { @files.exist?(_1 + '.git') }
        end
      end
    end
  end
end
