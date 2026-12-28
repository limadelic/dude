require_relative 'disk'
require_relative '../../env'
require_relative '../../transcript/permission_mode'

module Dude
  module Dudes
    module Resume
      class TranscriptMode
        def initialize(session, disk: Disk.new,
          permission: Transcript::PermissionMode)
          @session = session
          @disk = disk
          @permission = permission
        end

        def mode
          path = newest
          path && @permission.new(path).call
        end

        private

        def newest
          @disk.glob("#{Env.claude}/projects/*/#{@session}.jsonl")
            .max_by { mtime(_1) }
        end

        def mtime(path)
          @disk.mtime(path)
        rescue SystemCallError
          Time.at(0)
        end
      end
    end
  end
end
