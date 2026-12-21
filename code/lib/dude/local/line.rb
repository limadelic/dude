require_relative 'block'
require_relative 'merge'
require_relative 'writer'
require_relative '../status_line/status_file'

module Dude
  module Local
    class Line
      COMPACT = 'compact'
      NEW_CONTEXT = %w[startup clear compact]

      def initialize(input, claude)
        @input = input
        @block = Block.new(input, claude)
      end

      def call
        forget_base if NEW_CONTEXT.include?(@input['source'])
        return local if @input['source'] == COMPACT

        @block.header
      end

      def mark
        @merge.mark if @pid
      end

      private

      def forget_base
        home = Dude::StatusLine::StatusFile.home
        status = Dude::StatusLine::StatusFile.load(home)
        bases = status['base']
        return unless bases.is_a?(Hash) && bases.key?(@input['session_id'])

        Dude::StatusLine::StatusFile.save(
          home, status.merge('base' => bases.except(@input['session_id']))
        )
      end

      def local
        @merge = Merge.new(@input['transcript_path'])
        @pid = Writer.new(@input, @merge, @block).call
        @block.header
      end
    end
  end
end
