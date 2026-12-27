require_relative '../format'
require_relative 'daily_checkpoint'
require_relative '../rate_limit'

module Dude
  module StatusLine
    module Spend
      class EnterpriseSpend
        include Dude::StatusLine::Format
        def initialize(month_spend, today_spend, time_provider = nil,
          date_provider = nil, checkpoint = nil, limit = nil,
          rates = RateLimit)
          @month_spend, @today_spend, @limit = month_spend, today_spend, limit
          @time_provider = time_provider || method(:default_time)
          @date_provider = date_provider || method(:default_date)
          @checkpoint = checkpoint
          @rates = rates
        end

        def daily_bar
          return dollars_bar('🌞', @today_spend) unless limit?

          daily_budget = day_budget
          return nil if bad_budget?(daily_budget)

          day_limit(daily_budget).to_s
        end

        def monthly_bar
          return dollars_bar('🌛', @month_spend) unless limit?

          used_pct = (@month_spend / @limit) * 100
          month_limit(used_pct).to_s
        end

        private

        def limit?
          @limit.to_f.positive?
        end

        def dollars_bar(emoji, spent)
          format('%s $%.2f', emoji, spent)
        end

        def bad_budget?(budget)
          budget.nil? || !budget.finite? || budget <= 0
        end

        def day_limit(budget)
          used_pct = (@today_spend / budget) * 100
          @rates.new(
            used_pct: used_pct,
            resets_at: day_reset,
            window_len: 86400,
            emoji: '🌞',
            clock: @time_provider
          )
        end

        def month_limit(used_pct)
          @rates.new(
            used_pct: used_pct,
            resets_at: month_reset,
            window_len: month_length,
            emoji: '🌛',
            clock: @time_provider
          )
        end

        def saved
          (@checkpoint || DailyCheckpoint.new).read
        end

        def fresh?(data)
          current_date = @date_provider.call.to_s
          data[:date] == current_date &&
            data[:month_spend_at_day_start] &&
            data[:days_left] > 0
        end

        def default_time
          Time.now
        end

        def default_date
          Date.today
        end

        def day_budget
          checkpoint_data = saved
          return nil unless fresh?(checkpoint_data)

          (@limit - checkpoint_data[:month_spend_at_day_start]) /
            checkpoint_data[:days_left]
        end

        def day_reset
          now = @time_provider.call
          midnight = Time.new(now.year, now.month, now.day, 0, 0, 0)
          (midnight + 86400).to_i
        end

        def month_reset
          next_month_time = month_end
          next_month_time.to_i
        end

        def month_length
          end_of_month = month_end
          start_of_month = month_start
          (end_of_month - start_of_month).to_i
        end

        def month_end
          now = @time_provider.call
          month = now.month == 12 ? 1 : now.month + 1
          year = now.month == 12 ? now.year + 1 : now.year
          Time.new(year, month, 1, 0, 0, 0)
        end

        def month_start
          now = @time_provider.call
          Time.new(now.year, now.month, 1, 0, 0, 0)
        end
      end
    end
  end
end
