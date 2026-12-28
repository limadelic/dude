require_relative '../files'

module Dude
  class Uninstall
    def self.real_path = RealPath

    module RealPath
      def self.of(path)
        Files.realpath(path)
      rescue SystemCallError
        nil
      end

      def self.folder(path) = of(path) || path
    end
  end
end
