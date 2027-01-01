require_relative '../../env'
require_relative '../../files'
require_relative '../../shell'

module Dude
  module Dudes
    module Dom
      class Folder
        def path = Env.here

        def link(links)
          Files.mkdir_p(dir)
          links.each { Files.symlink(_1, File.join(dir, _2)) }
        end

        def target(name) = Files.readlink(File.join(dir, name))

        def pointing?(name, path)
          Files.symlink?(File.join(dir, name)) && target(name) == path
        end

        def point(name, path)
          Files.mkdir_p(dir)
          link = File.join(dir, name)
          temp = "#{link}.tmp.#{Shell.pid}"
          Files.symlink(path, temp)
          Files.rename(temp, link)
        end

        private

        def dir = File.join(Env.home, 'dom')
      end
    end
  end
end
