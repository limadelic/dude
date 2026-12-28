module Dude
  module Commit
    class GitRevert
      TEST_NAME = /(_spec|_test|\.spec|\.test|Test|Tests)\z/

      def initialize(files, shell: Kernel)
        @files = files
        @shell = shell
      end

      def execute
        sources.each { |f| @shell.system('git', 'checkout', '--', f) }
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
