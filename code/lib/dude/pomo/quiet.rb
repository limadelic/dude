module Dude
  module Pomo
    class Quiet
      EVENING = 16 * 60 + 20

      def initialize(now)
        @time = Time.at(now)
      end

      def lunch? = @time.hour == 12

      def evening? = minute_of_day >= EVENING

      def lunch_end = Time.local(@time.year, @time.month, @time.day, 13).to_i

      private

      def minute_of_day = @time.hour * 60 + @time.min
    end
  end
end
