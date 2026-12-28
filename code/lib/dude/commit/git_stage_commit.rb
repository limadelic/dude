require_relative '../shell'
require_relative '../terminal'

module Dude
  module Commit
    class GitStageCommit
      include Shell

      def initialize(files)
        @files = files
      end

      def execute
        fail_commit unless stage
        fail_commit unless commit
      end

      private

      def stage
        run 'git', 'add', '--', *@files
      end

      def commit
        run 'git', 'commit', '-m', "TCR: #{names}", '--', *@files
      end

      def names
        @files.map { |f| File.basename(f) }.join(', ')
      end

      def fail_commit
        Terminal.abort "cannot commit #{names}"
      end
    end
  end
end
