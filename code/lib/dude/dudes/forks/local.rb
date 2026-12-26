require 'fileutils'
require 'tmpdir'
require_relative '../../local/resolver'

module Dude
  module Dudes
    module Forks
      class Local
        def initialize(name)
          @name = name
        end

        def make
          path = Dude::Local::Resolver.path_of(@name, known: true)
          return unless path && File.directory?(File.dirname(path))
          return if File.exist?(path)

          File.write(path, "# #{@name}\n")
          @made = path
        end

        def drop
          return unless @made

          FileUtils.mv(@made, Dir.mktmpdir)
        end
      end
    end
  end
end
