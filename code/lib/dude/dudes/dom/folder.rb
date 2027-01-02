require_relative '../../env'
require_relative '../../files'
require_relative '../../shell'
require_relative '../../refusal'

module Dude
  module Dudes
    module Dom
      class Folder
        Gone = Files::Gone

        def path = Env.here

        def link(links)
          Files.mkdir_p(dir)
          links.each { Files.symlink(_1, File.join(dir, _2)) }
        end

        def target(name)
          Files.readlink(File.join(dir, name))
        rescue Gone
          nil
        end

        def real(name) = Files.real(File.join(dir, name))

        def pointing?(name, path)
          Files.symlink?(File.join(dir, name)) && target(name) == path
        end

        def point(name, path)
          Files.mkdir_p(dir)
          link = File.join(dir, name)
          return refuse(link) if Files.exist?(link) && !Files.symlink?(link)

          swap(link, path)
        end

        def aim(name, path)
          link = File.join(dir, name)
          swap(link, path) if Files.symlink?(link)
        end

        private

        def refuse(link)
          kind = Files.directory?(link) ? 'folder' : 'file'
          raise Refusal, "#{Env.tilde(link)} is a #{kind}, not a link"
        end

        def swap(link, path)
          temp = "#{link}.tmp.#{Shell.pid}"
          Files.symlink(path, temp)
          Files.rename(temp, link)
        end

        def dir = File.join(Env.home, 'dom')
      end
    end
  end
end
