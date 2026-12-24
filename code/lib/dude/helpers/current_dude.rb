module Dude
  module Helpers
    module CurrentDude
      private

      def current_dude
        require_relative '../dudes/dudes'
        current_dudes.current or raise "No dude running"
      end

      def current_dudes
        @current_dudes ||= Dude::Dudes::Dudes.new
      end
    end
  end
end
