module Dude
  module Local
    module Gate
      class Refusal
        def initialize(own, target)
          @own = own
          @target = target
        end

        def text
          "Blocked: #{reason}. Send the line to the dude that owns #{@target}."
        end

        private

        def reason
          return 'no local resolved for this session' unless @own

          "you can only write your own local: #{@own}"
        end
      end
    end
  end
end
