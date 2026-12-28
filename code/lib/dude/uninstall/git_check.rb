require 'pathname'
require_relative '../shell'
require_relative '../files'

module Dude
  class Uninstall
    class GitCheck
      def self.reason = REASON

      include Shell

      REASON = 'git tracks it or cannot check it'.freeze

      def tracked?(path)
        out, _err, status = run(path)
        return !out.empty? if status.success?

        !outside_repo?(path)
      rescue Errno::ENOENT
        true
      end

      private

      def run(path)
        capture3(
          'git', '-C', File.dirname(path), 'ls-files', '--', File.basename(path)
        )
      end

      def outside_repo?(path)
        Pathname.new(path).expand_path.ascend.none? do |dir|
          Files.exist?((dir + '.git').to_s)
        end
      end
    end
  end
end
