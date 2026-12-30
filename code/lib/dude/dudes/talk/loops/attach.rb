module Dude
  module Dudes
    module Talk
      module Loops
        module Attach
          TEXT = 'waits on a prompt, attach to answer'

          def self.prompt?(row)
            row['status'] == 'waiting' && row['waitingFor'] != 'input needed'
          end
        end
      end
    end
  end
end
