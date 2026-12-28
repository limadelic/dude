require_relative '../../env'
require_relative '../../files'

module Dude
  module Dudes
    module Birth
      class TranscriptFile
        def initialize(id)
          @id = id
        end

        def exist?
          Files.glob("#{Env.claude}/projects/*/#{@id}.jsonl").any?
        end
      end
    end
  end
end
