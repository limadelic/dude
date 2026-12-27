module Dude
  module Commit
    class GitRevert
      def initialize(files, shell: Kernel)
        @files = files
        @shell = shell
      end

      def execute
        @files.each { |f| @shell.system("git checkout #{f}") }
      end
    end
  end
end
