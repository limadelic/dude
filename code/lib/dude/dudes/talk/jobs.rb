module Dude
  module Dudes
    module Talk
      class Jobs
        def read(id)
          File.read("#{Dir.home}/.claude/jobs/#{id}/state.json")
        rescue SystemCallError
          nil
        end
      end
    end
  end
end
