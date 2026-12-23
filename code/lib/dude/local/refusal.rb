module Dude
  module Local
    class Refusal
      def initialize(own, target)
        @own = own
        @target = target
      end

      def text
        "Blocked: #{reason}. Send the line to the silo that owns #{@target}."
      end

      private

      def reason
        return 'no local resolved for this session' unless @own

        "you can only write your own local: #{@own}"
      end
    end
  end
end
