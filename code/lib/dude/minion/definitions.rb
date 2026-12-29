require_relative '../files'

module Dude
  class Minion
    class Definitions
      def initialize(home, cwd = nil)
        @home = home
        @cwd = cwd
      end

      def text(name)
        path = paths(name).find { Files.exist?(_1) }
        path ? Files.text(path) : ''
      end

      private

      def paths(name)
        return [] unless name.is_a?(String)

        project = @cwd && File.join(@cwd, '.claude')
        [project, @home].compact.map { File.join(_1, 'agents', "#{name}.md") }
      end
    end
  end
end
