module Dude
  class Compact
    class Local
      FORK = /\s*⑂\s*(.+)\z/
      DOM = /\A[^.]+\./
      ROOT = 'CLAUDE.local.md'
      LABEL = /\A[A-Za-z0-9._-]+/

      def initialize(name, cwd)
        @name = name
        @cwd = cwd
      end

      def path
        found(fork ? fork_paths : silo_paths)
      end

      def base
        @name.sub(FORK, '').sub(DOM, '')
      end

      private

      def fork
        @name[FORK, 1]
      end

      def fork_paths
        [own_fork_path, indexed_fork_path]
      end

      def own_fork_path
        File.join(@cwd, "CLAUDE.local.#{fork}.md")
      end

      def indexed_fork_path
        entry = index[/^- #{Regexp.escape(fork)}: (.+)$/, 1]
        File.expand_path(entry.strip, @cwd) if entry
      end

      def index
        File.exist?(root_path) ? File.read(root_path) : ''
      end

      def root_path
        File.join(@cwd, ROOT)
      end

      def found(candidates)
        candidates.compact.find { |candidate| File.exist?(candidate) }
      end

      def silo_paths
        [home_path, *dirs.map { |dir| File.join(dir, ROOT) }]
      end

      def home_path
        File.join(@cwd, ROOT) if label == base
      end

      def label
        File.basename(@cwd)[LABEL]
      end

      def dirs
        [silos_dir, claude_silos_dir]
      end

      def silos_dir
        File.join(@cwd, 'silos', base)
      end

      def claude_silos_dir
        File.join(@cwd, '.claude', 'silos', base)
      end
    end
  end
end
