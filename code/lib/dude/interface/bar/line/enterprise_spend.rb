require_relative '../../../clock'
require_relative '../../../usage/spend/daily_checkpoint'
require_relative 'rate_limit'

module Dude
  module Interface
    class Bar
      module Line
        class EnterpriseSpend
          DailyCheckpoint = Usage::Spend::DailyCheckpoint

          def initialize(month_spend, today_spend, checkpoint, limit,
            rates: RateLimit)
            @month_spend, @today_spend, @limit = month_spend, today_spend, limit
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
            rate(used_pct, day_reset, 86400, '🌞')
          end

          def month_limit(used_pct)
            rate(used_pct, month_reset, month_length, '🌛')
          end

          def rate(used_pct, resets_at, window_len, emoji)
            @rates.new(
              used_pct: used_pct,
              resets_at: resets_at,
              window_len: window_len,
              emoji: emoji
            )
          end

          def saved
            (@checkpoint || DailyCheckpoint.new).read
          end

          def fresh?(data)
            current_date = Clock.today.to_s
            data[:date] == current_date &&
              data[:month_spend_at_day_start]
          end

          def day_budget
            checkpoint_data = saved
            return nil unless fresh?(checkpoint_data)

            (@limit - checkpoint_data[:month_spend_at_day_start]) /
              checkpoint_data[:days_left]
          end

          def day_reset
            now = Clock.now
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
            now = Clock.now
            month = now.month == 12 ? 1 : now.month + 1
            year = now.month == 12 ? now.year + 1 : now.year
            Time.new(year, month, 1, 0, 0, 0)
          end

          def month_start
            now = Clock.now
            Time.new(now.year, now.month, 1, 0, 0, 0)
          end
        end
      end
    end
  end
end
