require_relative 'transcript_file'

module Dude
  module Dudes
    module Birth
      class TranscriptWait
        LOOKS = 100
        STEP = 0.1

        def initialize(id)
          @id = id
        end

        def call
          LOOKS.times.any? do |look|
            sleep STEP if look.positive?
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
