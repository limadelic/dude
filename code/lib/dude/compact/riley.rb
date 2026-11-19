module Dude
  class Compact
    class Riley
      FORK = /\s*⑂\s*(.+)\z/
      DOM = /\A[^.]+\./
      LINE = /\A-\s*Riley:/i

      def initialize(name, cwd)
        @name = name
        @cwd = cwd
      end

      def line
        local = found
        return unless local

        File.read(local).split("\n").find { |text| text.match?(LINE) }&.strip
      end

      private

      def found
        paths.find { |path| File.exist?(path) }
      end

      def paths
        dirs.map { |dir| File.join(dir, file) }
      end

      def dirs
        [cwd_dir, silos_dir, claude_silos_dir]
      end

      def cwd_dir
        @cwd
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
