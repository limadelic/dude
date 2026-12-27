module Dude
  class Uninstall
    module RealPath
      def self.of(path)
        File.realpath(path)
      rescue SystemCallError
        nil
      end

      def self.folder(path) = of(path) || path
    end
  end
end
