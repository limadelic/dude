require_relative '../../claude/transcript/record'
require_relative '../../clock'

module Dude
  module Dudes
    module Birth
      class TranscriptWait
        Record = Claude::Transcript::Record
        LOOKS = 100
        STEP = 0.1

        def initialize(id)
          @id = id
        end

        def call
          LOOKS.times.any? do |look|
            Clock.pause STEP if look.positive?
            found?
          end
        end

        private

        def found?
          Record.new(@id).exist?
        end
      end
    end
  end
end
