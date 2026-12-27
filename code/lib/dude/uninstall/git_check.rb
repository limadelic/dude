require 'open3'
require 'pathname'

module Dude
  class Uninstall
    class GitCheck
      REASON = 'git tracks it or cannot check it'.freeze

      def initialize(files: File)
        @files = files
      end

      def tracked?(path)
        out, _err, status = run(path)
        return !out.empty? if status.success?

        !outside_repo?(path)
      rescue Errno::ENOENT
        true
      end

      private

      def run(path)
        Open3.capture3(
          'git', '-C', File.dirname(path), 'ls-files', '--', File.basename(path)
        )
      end

      def outside_repo?(path)
        Pathname.new(path).expand_path.ascend.none? do |dir|
          @files.exist?((dir + '.git').to_s)
        end
      end
    end
  end
end
