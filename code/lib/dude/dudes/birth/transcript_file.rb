module Dude
  module Dudes
    module Birth
      class TranscriptFile
        def initialize(id)
          @id = id
        end

        def exist?
          Dir.glob("#{Dir.home}/.claude/projects/*/#{@id}.jsonl").any?
        end
      end
    end
  end
end
