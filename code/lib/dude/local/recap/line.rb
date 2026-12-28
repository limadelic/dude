require_relative '../block'
require_relative 'base'
require_relative 'compact'

module Dude
  module Local
    def self.line(...) = Recap.line(...)

    module Recap
      def self.line(...) = Line.new(...)

      class Line
        PRE_COMPACT = 'PreCompact'
        NEW_CONTEXT = %w[startup clear compact]

        def initialize(
          input, block,
          base: Base.new(input['session_id']),
          compact: Compact.new(input['transcript_path'], block)
        )
          @input = input
          @block = block
          @base = base
          @compact = compact
        end

        def call
          @base.forget if NEW_CONTEXT.include?(@input['source'])
          return @compact.call if @input['hook_event_name'] == PRE_COMPACT

          @block.header
        end
      end
    end
  end
end
