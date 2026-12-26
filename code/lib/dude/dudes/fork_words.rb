module Dude
  module Dudes
    class ForkWords
      def initialize(name)
        @name = name
      end

      def made = "made: #{@name}"

      def failed(error)
        return 'failed: interrupted' if error.is_a?(SignalException)

        "failed: #{@name}: #{error.message}"
      end
    end
  end
end
