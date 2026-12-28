require_relative '../../files'

module Dude
  module Dudes
    module Talk
      class Jobs
        def read(id)
          Files.text("#{Dir.home}/.claude/jobs/#{id}/state.json")
        end
      end
    end
  end
end
