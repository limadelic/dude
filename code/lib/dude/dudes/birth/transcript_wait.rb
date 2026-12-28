require_relative 'transcript_file'
require_relative '../../clock'

module Dude
  module Dudes
    module Birth
      class TranscriptWait
        LOOKS = 100
        STEP = 0.1

        def initialize(id, clock = Clock)
          @id = id
          @clock = clock
        end

        def call
          LOOKS.times.any? do |look|
            @clock.pause STEP if look.positive?
            found?
          end
        end

        private

        def found?
          TranscriptFile.new(@id).exist?
        end
      end
    end
  end
end
