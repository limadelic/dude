require_relative '../../shell'
require_relative '../../terminal'

module Dude
  module Start
    module Commit
      class GitStageCommit
        def initialize(files)
          @files = files
        end

        def execute
          fail_commit unless stage
          fail_commit unless commit
        end

        private

        def stage
          Shell.run 'git', 'add', '--', *@files
        end

        def commit
          Shell.run 'git', 'commit', '-m', "TCR: #{names}", '--', *@files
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
end
