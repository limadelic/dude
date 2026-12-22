module Dude
  module Local
    class Location
      def initialize(cwd)
        @cwd = cwd
      end

      def expand(path)
        File.expand_path(expanded(path), @cwd)
      end

      def real(path)
        return File.realpath(path) if File.exist?(path)

        File.join(File.realpath(File.dirname(path)), File.basename(path))
      rescue Errno::ENOENT
        path
      end

      private

      def expanded(path)
        home = Dir.home
        path.sub(/\A~(?=\/|\z)/, home).gsub(/\$(?:\{HOME\}|HOME)/, home)
      end
    end
  end
end
