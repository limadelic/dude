require_relative '../../claude'

module Dude
  module Dudes
    module Sleep
      module Run
        class Id
          Failed = Claude::Failed

          def self.parse(out)
            out[/backgrounded\W+(\h+)/, 1]
          end

          def self.launch(*arguments, chdir:)
            out = Claude.start(*arguments, chdir: chdir)
            parse(out) || raise(Failed, 'claude gave no job id')
          end
        end
      end
    end
  end
end
