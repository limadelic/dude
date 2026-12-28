require_relative '../../env'
require_relative '../../files'

module Dude
  module Dudes
    module Talk
      class Jobs
        def read(id)
          Files.text("#{Env.claude}/jobs/#{id}/state.json")
        end
      end
    end
  end
end
