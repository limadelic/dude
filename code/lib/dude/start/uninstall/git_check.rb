require 'pathname'
require_relative '../../env'
require_relative '../../shell'
require_relative '../../files'

module Dude
  module Start
    class Uninstall
      class GitCheck
        REASON = 'git tracks it or cannot check it'.freeze

        def tracked?(path)
          out, _err, status = run(path)
          return true unless status
          return !out.empty? if status.success?

          !outside_repo?(path)
        end

        private

        def run(path)
          Shell.capture3(
            'git', '-C', File.dirname(path),
            'ls-files', '--', File.basename(path)
          )
        end

        def outside_repo?(path)
          Pathname.new(Env.expand(path)).ascend.none? do |dir|
            Files.exist?((dir + '.git').to_s)
          end
        end
      end
    end
  end
end
