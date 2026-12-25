require 'fileutils'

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
      end

      def run
        present = PATHS.select { file?(_1) && !@keep.include?(_1) }
        stays = present.select { tracked?(_1) }
        (present - stays).each { move_to(_1) }
        remove_dude_folder
        stays
      end

      private

      def file?(path) = File.file?(File.join(@home, path))

      def tracked?(path)
        system(
          'git', '-C', @home, 'ls-files', '--error-unmatch', '--', path,
          out: File::NULL, err: File::NULL
        ) != false
      end

      def move_to(path)
        target = File.join(@folder, path)
        FileUtils.mkdir_p(File.dirname(target))
        FileUtils.mv(File.join(@home, path), target)
      end

      def remove_dude_folder
        dir = File.join(@home, 'dude')
        return if File.symlink?(dir) || !Dir.exist?(dir)

        Dir.rmdir(dir) if Dir.empty?(dir)
      end
    end
  end
end
