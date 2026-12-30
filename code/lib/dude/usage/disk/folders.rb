require_relative '../../env'
require_relative '../../files'

module Dude
  module Usage
    module Disk
      class Folders
        TMP = '/private/tmp'.freeze

        attr_reader :home, :tmp

        def initialize(tmp = TMP)
          @home = Env.claude
          @tmp = tmp
        end

        def list
          [
            *inside(File.join(home, 'jobs')),
            *inside(File.join(home, 'dude', 'off')),
            *inside(tmp),
            File.join(home, 'projects')
          ]
        end

        private

        def inside(dir)
          paths = Files.entries(dir).map { |name| File.join(dir, name) }
          paths.select do |path|
            Files.directory?(path) && !Files.symlink?(path)
          end
        end
      end
    end
  end
end
