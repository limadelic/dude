module Dude
  module Commit
    class GitStageCommit
      def initialize(files, shell: Kernel)
        @files = files
        @shell = shell
      end

      def execute
        fail_commit unless stage
        fail_commit unless commit
      end

      private

      def stage
        @shell.system('git', 'add', '--', *@files)
      end

      def commit
        @shell.system('git', 'commit', '-m', "TCR: #{names}", '--', *@files)
      end

      def names
        @files.map { |f| File.basename(f) }.join(', ')
      end

      def fail_commit
        abort "failed: cannot commit #{names}"
      end
    end
  end
end
