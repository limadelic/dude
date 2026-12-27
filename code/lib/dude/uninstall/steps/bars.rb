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

        def initialize(home, folder)
          @dir = File.join(home, 'dude', 'bars')
          @folder = File.join(folder, 'dude', 'bars')
        end

        def run
          return [] if File.symlink?(@dir) || !Dir.exist?(@dir)

          sweep
          []
        rescue SystemCallError
          ['dude/bars (cannot read)']
        end

        private

        def sweep
          tracked = tracked_names
          Dir.children(@dir).each { move(_1, tracked) } if tracked
          Dir.rmdir(@dir) if Dir.empty?(@dir)
        end

        def move(name, tracked)
          from = File.join(@dir, name)
          return unless own?(name, from, tracked)

          Mover.move(from, File.join(@folder, name))
        end

        def own?(name, from, tracked)
          return false if tracked.include?(name) || !File.lstat(from).file?

          ours?(name[FILE, 1]) && shape?(from)
        end

        def ours?(id)
          id.is_a?(String) && StatusLine::BarSnapshot::ID.match?(id)
        end

        def shape?(path)
          data = JSON.parse(File.read(path))
          data.is_a?(Hash) && SHAPES.include?(data.keys.sort)
        rescue StandardError
          false
        end

        def tracked_names
          out, _err, status = Open3.capture3(
            'git', '-C', @dir, 'ls-files', '--', '.'
          )
          return out.lines.map(&:chomp) if status.success?

          outside? ? [] : nil
        rescue Errno::ENOENT
          nil
        end

        def outside?
          Pathname.new(@dir).expand_path.ascend.none? { (_1 + '.git').exist? }
        end
      end
    end
  end
end
