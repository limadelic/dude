module Dude
  module Local
    class Stamp
      MONTHS = %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec]

      def initialize(time)
        @time = time
      end

      def call
        "#{MONTHS[@time.month - 1]} #{@time.day} #{clock}"
      end

      private

      def clock
        hour = @time.hour % 12
        hour = 12 if hour.zero?
        format('%d:%02d %s', hour, @time.min, @time.hour < 12 ? 'AM' : 'PM')
      end
    end
  end
end
