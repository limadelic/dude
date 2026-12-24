require_relative 'block'
require_relative '../status_line/status_file'

module Dude
  module Local
    class Line
      NEW_CONTEXT = %w[startup clear compact]

      def initialize(input, block)
        @input = input
        @block = block
      end

      def call
        forget_base if NEW_CONTEXT.include?(@input['source'])

        @block.header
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
    end
  end
end
