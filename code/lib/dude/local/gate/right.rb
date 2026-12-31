require_relative '../../env'
require_relative 'refusal'

module Dude
  module Local
    module Gate
      class Right
        def initialize(own, name)
          @own = own
          @name = name
        end

        def refused? = @own.name && @own.name != @name

        def reason
          own = @own.path && Env.tilde(@own.path)
          Refusal.new(own, nil).reason
        end
      end
    end
  end
end
