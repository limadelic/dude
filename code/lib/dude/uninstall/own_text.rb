require_relative '../dudes/home'

module Dude
  class Uninstall
    class OwnText
      def initialize(home, name, dom)
        @home = home
        @name = name
        @dom = dom
      end

      def dude?
        files = ::Dude::Dudes::Home.files(@name, @dom)
        Dir.children(@home).sort == files.keys.sort &&
          files.all? { |file, text| written?(file, text) }
      end

      private

      def written?(file, text)
        path = File.join(@home, file)
        File.file?(path) && !File.symlink?(path) &&
          File.binread(path) == text.b
      end
    end
  end
end
