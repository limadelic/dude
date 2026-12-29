require_relative '../../env'
require_relative '../../files'
require_relative '../../transcript/permission_mode'

module Dude
  module Dudes
    module Resume
      class TranscriptMode
        PermissionMode = Transcript::PermissionMode

        def initialize(session, permission: PermissionMode)
          @session = session
          @permission = permission
        end

        def mode
          path = newest
          path && @permission.new(path).call
        end

        private

        def newest
          Files.glob("#{Env.claude}/projects/*/#{@session}.jsonl")
            .max_by { mtime(_1) }
        end

        def mtime(path)
          Files.mtime(path)
        rescue SystemCallError
          Time.at(0)
        end
      end
    end
  end
end
