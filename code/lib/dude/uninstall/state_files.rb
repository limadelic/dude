require 'fileutils'
require_relative 'git_check'
require_relative 'mover'

module Dude
  class Uninstall
    class StateFiles
      PATHS = %w[
        dude/bar.json dude/settings.json dude/usage_cache.json
        dude/usage_cache.json.lock .spend-cache.json status.json
      ].freeze

      def initialize(home, folder, keep: [])
        @home = home
        @folder = folder
        @keep = keep
        @git = GitCheck.new
      end

      def run
        present = PATHS.select { file?(_1) && !@keep.include?(_1) }
        notes = present.filter_map { review(_1) }
        remove_dude_folder
        notes
      end

      private

      def file?(path) = File.file?(File.join(@home, path))

      def review(path)
        from = File.join(@home, path)
        return "#{path} (#{GitCheck::REASON})" if @git.tracked?(from)
        return if Mover.move(from, File.join(@folder, path))

        "#{path} (cannot move)"
      end

      def remove_dude_folder
        dir = File.join(@home, 'dude')
        return if File.symlink?(dir) || !Dir.exist?(dir)

        Dir.rmdir(dir) if Dir.empty?(dir)
      end
    end
  end
end
