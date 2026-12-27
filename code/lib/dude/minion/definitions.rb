module Dude
  class Minion
    class Definitions
      def initialize(home, cwd = nil, files = File)
        @home = home
        @cwd = cwd
        @files = files
      end

      def text(name)
        path = paths(name).find { @files.exist?(_1) }
        path ? @files.read(path) : ''
      rescue SystemCallError
        nil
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
