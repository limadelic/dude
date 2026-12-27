module Dude
  module Dudes
    module Talk
      class Jobs
        def initialize(disk = File)
          @disk = disk
        end

        def read(id)
          @disk.read("#{Dir.home}/.claude/jobs/#{id}/state.json")
        rescue SystemCallError
          nil
        end
      end
    end
  end
end
