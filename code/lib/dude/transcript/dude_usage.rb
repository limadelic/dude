module Dude
  module Transcript
    class DudeUsage
      def initialize(cache, sessions_to_dudes, window)
        @cache = cache
        @sessions_to_dudes = sessions_to_dudes
        @window = window
      end

      def cost(dude_id)
        @sessions_to_dudes.sum do |session_id, mapped_dude|
          mapped_dude == dude_id ? @cache.cost(@window, session_id) : 0
        end
      end

      def active_count
        dude_costs_map.count { |_, c| c > 0 }
      end

      def ratio(dude_id)
        return nil if dude_id.nil?
        return nil if active_count == 0
        return nil if cost(dude_id) == 0

        average = dude_costs_map.values.sum / active_count.to_f
        cost(dude_id) / average
      end

      private

      def dude_costs_map
        @sessions_to_dudes.reduce({}) do |costs, (session_id, dude_id)|
          costs[dude_id] =
            (costs[dude_id] || 0) + @cache.cost(@window, session_id) if dude_id
          costs
        end
      end
    end
  end
end
