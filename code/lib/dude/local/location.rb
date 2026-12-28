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
        path = expanded(path)
        return File.realpath(path) if File.exist?(path)

        dir = File.dirname(path)
        return path unless File.directory?(dir)

        File.join(File.realpath(dir), File.basename(path))
      end

      private

      def expanded(path)
        home = Dir.home
        path.sub(/\A~(?=\/|\z)/, home).gsub(/\$(?:\{HOME\}|HOME)/, home)
      end
    end
  end
end
