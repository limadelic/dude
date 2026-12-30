require_relative '../../../claude/cli'

module Dude
  module Dudes
    module Sleep
      module Run
        class Id
          Cli = Claude::Cli
          Failed = Claude::Failure::Failed

          def self.parse(out)
            out[/backgrounded\W+(\h+)/, 1]
          end

          def self.launch(*arguments, chdir:)
            out = Cli.start(*arguments, chdir: chdir)
            parse(out) || raise(Failed, 'claude gave no job id')
          end
        end
      end
    end
  end
end
