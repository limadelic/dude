require_relative '../../shell'

module Dude
  module Start
    module Commit
      class GitRevert
        TEST_NAME = /(_spec|_test|\.spec|\.test|Test|Tests)\z/

        def initialize(files)
          @files = files
        end

        def execute
          sources.each { |f| Shell.run 'git', 'checkout', '--', f }
        end

        private

        def sources
          @files.reject { |f| test?(f) }
        end

        def test?(file)
          TEST_NAME.match?(File.basename(file, File.extname(file)))
        end
      end
    end
  end
end
