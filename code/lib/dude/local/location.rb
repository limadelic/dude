require 'pathname'
require_relative '../env'
require_relative '../files'

module Dude
  module Local
    class Location
      def initialize(cwd)
        @cwd = cwd
      end

      def ancestors = Pathname.new(@cwd).ascend.map(&:to_s).reverse

      def expand(path)
        File.expand_path(expanded(path), @cwd)
      end

      def real(path)
        path = expanded(path)
        return Files.realpath(path) if Files.exist?(path)

        dir = File.dirname(path)
        return path unless Files.directory?(dir)

        File.join(Files.realpath(dir), File.basename(path))
      end

      private

      def expanded(path)
        home = Env.home
        path.sub(/\A~(?=\/|\z)/, home).gsub(/\$(?:\{HOME\}|HOME)/, home)
      end
    end
  end
end
