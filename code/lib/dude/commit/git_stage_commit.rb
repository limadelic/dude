module Dude
  module Commit
    class GitStageCommit
      def initialize(files, shell: Kernel)
        @files = files
        @shell = shell
      end

      def execute
        @files.each { |f| @shell.system("git add #{f}") }
        @shell.system("git commit -m \"TCR: auto-commit\" 2>&1")
      end
    end
  end
end
