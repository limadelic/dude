require_relative '../../env'
require_relative '../../files'

module Dude
  module Dudes
    module Dom
      class Folder
        def path = Env.here

        def link(links)
          Files.mkdir_p(dir)
          links.each { Files.symlink(_1, File.join(dir, _2)) }
        end

        private

        def dir = File.join(Env.home, 'dom')
      end
    end
  end
end
