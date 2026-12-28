require_relative '../env'
require_relative '../files'

module Dude
  module Disk
    class Folders
      TMP = '/private/tmp'.freeze

      attr_reader :home, :tmp

      def initialize(home = Env.claude, tmp = TMP)
        @home = home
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
        paths = Files.children(dir).map { |name| File.join(dir, name) }
        paths.select { |path| Files.directory?(path) && !Files.symlink?(path) }
      rescue Errno::ENOENT
        []
      end
    end
  end
end
