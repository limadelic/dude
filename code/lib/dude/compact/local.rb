module Dude
  class Compact
    class Local
      FORK = /\s*⑂\s*(.+)\z/
      DOM = /\A[^.]+\./

      def initialize(name, cwd)
        @name = name
        @cwd = cwd
      end

      def path
        paths.find { |candidate| File.exist?(candidate) }
      end

      private

      def paths
        dirs.map { |dir| File.join(dir, file) }
      end

      def dirs
        [@cwd, silos_dir, claude_silos_dir]
      end

      def silos_dir
        File.join(@cwd, 'silos', base)
      end

      def claude_silos_dir
        File.join(@cwd, '.claude', 'silos', base)
      end

      def base
        @name.sub(FORK, '').sub(DOM, '')
      end

      def file
        fork = @name[FORK, 1]
        fork ? "CLAUDE.local.#{fork}.md" : 'CLAUDE.local.md'
      end
    end
  end
end
