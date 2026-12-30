require_relative '../../dudes/home'
require_relative '../../files'

module Dude
  module Start
    class Uninstall
      class OwnText
        Home = Dude::Dudes::Home

        def initialize(home, name, dom)
          @home = home
          @name = name
          @dom = dom
        end

        def dude?
          files = Home.files(@name, @dom)
          Files.children(@home).sort == files.keys.sort &&
            files.all? { |file, text| written?(file, text) }
        end

        private

        def written?(file, text)
          path = File.join(@home, file)
          Files.file?(path) && !Files.symlink?(path) &&
            Files.binread(path) == text.b
        end
      end
    end
  end
end
