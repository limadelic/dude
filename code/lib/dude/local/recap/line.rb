require_relative '../block'
require_relative 'compact'

module Dude
  module Local
    module Recap
      class Line
        PRE_COMPACT = 'PreCompact'

        def initialize(
          input, block,
          compact: Compact.new(input['transcript_path'], block)
        )
          @input = input
          @block = block
          @compact = compact
        end

        def call
          return @compact.call if @input['hook_event_name'] == PRE_COMPACT

          @block.header
        end
      end
    end
  end
end
