require_relative '../../local/resolver'
require_relative '../../files'

module Dude
  module Dudes
    module Forks
      class LocalCopy
        def initialize(name)
          @name = name
        end

        def make
          path = Dude::Local::Resolver.path_of(@name, known: true)
          return unless path && Files.directory?(File.dirname(path))
          return if Files.exist?(path)

          Files.write(path, "# #{@name}\n")
          @made = path
        end

        def drop
          return unless @made

          Files.mv(@made, Files.mktmpdir)
        end
      end
    end
  end
end
