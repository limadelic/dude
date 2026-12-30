require_relative '../../env'
require_relative '../../files'

module Dude
  module Claude
    module Transcript
      class Record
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
