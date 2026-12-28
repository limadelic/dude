require_relative '../files'
require_relative 'mover'
require_relative 'real_path'

module Dude
  class Uninstall
    class DomDisk
      def dir?(path) = Files.directory?(path)

      def readable?(path) = Files.readable?(path) && Files.executable?(path)

      def exist?(path) = Files.exist?(path)

      def link?(path) = Files.symlink?(path)

      def readlink(path) = Files.readlink(path)

      def children(path) = Files.children(path)

      def empty?(path) = Files.empty?(path)

      def rmdir(path) = Files.rmdir(path)

      def real(path) = RealPath.of(path)

      def move(from, to) = Mover.move(from, to)
    end
  end
end
