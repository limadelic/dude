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
        Env.expand(Env.home_in(path), @cwd)
      end

      def real(path)
        path = Env.home_in(path)
        return Files.realpath(path) if Files.exist?(path)

        dir = File.dirname(path)
        return path unless Files.directory?(dir)

        File.join(Files.realpath(dir), File.basename(path))
      end
    end
  end
end
