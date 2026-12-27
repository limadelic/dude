require_relative 'mover'
require_relative 'real_path'

module Dude
  class Uninstall
    class DomDisk
      def dir?(path) = Dir.exist?(path)

      def readable?(path) = File.readable?(path) && File.executable?(path)

      def exist?(path) = File.exist?(path)

      def link?(path) = File.symlink?(path)

      def readlink(path) = File.readlink(path)

      def children(path) = Dir.children(path)

      def empty?(path) = Dir.empty?(path)

      def rmdir(path) = Dir.rmdir(path)

      def real(path) = RealPath.of(path)

      def move(from, to) = Mover.move(from, to)
    end
  end
end
