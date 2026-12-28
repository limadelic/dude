module Dude
  module Commit
    class GitStageCommit
      def initialize(files, shell: Kernel)
        @files = files
        @shell = shell
      end

      def execute
        @shell.system('git', 'add', '--', *@files)
        @shell.system('git', 'commit', '-m', "TCR: #{names}", '--', *@files)
      end

      private

      def names
        @files.map { |f| File.basename(f) }.join(', ')
      end
    end
  end
end
