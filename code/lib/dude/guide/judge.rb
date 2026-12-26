require_relative 'reject'
require_relative 'typed'

module Dude
  module Guide
    class Judge
      def allowed?(text)
        Typed.words(text)
        true
      rescue Reject
        false
      end
    end
  end
end
