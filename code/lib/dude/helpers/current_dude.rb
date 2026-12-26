module Dude
  module Helpers
    module CurrentDude
      private

      def current_dude
        require_relative '../pubs/dudes'
        current_dudes.current or abort 'failed: no dude running'
      end

      def current_dudes
        @current_dudes ||= Dude::Pubs::Dudes.new
      end
    end
  end
end
