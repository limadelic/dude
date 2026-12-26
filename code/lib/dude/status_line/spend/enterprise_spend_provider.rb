require_relative 'anthropic_token'
require_relative 'anthropic_spend_client'
require_relative 'spend_cache'
require_relative 'enterprise_spend'
require_relative 'daily_checkpoint'
require_relative 'memory_checkpoint'

module Dude
  module StatusLine
    module Spend
      class EnterpriseSpendProvider
        def initialize(session)
          @session = session
        end

        def get
          return @spend if defined?(@spend)

          @spend = build_spend_object
        end

        private

        def build_spend_object
          return saved_spend if ENV.key?('DUDE_NO_KEYCHAIN')

          live_spend
        rescue StandardError
          nil
        end

        def live_spend
          token = token_value
          return nil if token.nil? || token.empty?

          prepare_and_return_spend(token)
        end

        def saved_spend
          usage = Dude::StatusLine::Spend::SpendCache.new.saved
          return nil unless usage && usage[:spend]

          build_spend(usage)
        end

        def prepare_and_return_spend(token)
          usage = fetch_usage(token)
          return nil if usage[:spend].nil?

          ensure_daily_checkpoint_valid(usage[:spend])
          build_spend(usage)
        end

        def build_spend(usage)
          checkpoint = today_data(usage[:spend])
          today_spend = calculate_today_spend(usage[:spend], checkpoint)
          Dude::StatusLine::Spend::EnterpriseSpend.new(
            usage[:spend], today_spend, nil, nil, checkpoint, usage[:limit]
          )
        end

        def today_data(month_spend)
          data = Dude::StatusLine::Spend::DailyCheckpoint.new.read
          today = Date.today.to_s
          data = day_start(month_spend) if checkpoint_needs_update?(data, today)
          MemoryCheckpoint.new(data)
        end

        def day_start(month_spend)
          today = Date.today
          {
            spent: month_spend, date: today.to_s,
            month_spend_at_day_start: month_spend,
            days_left: days_left(today)
          }
        end

        def days_left(today)
          last_day = Date.new(today.year, today.month, -1)
          (last_day - today).to_i + 1
        end

        def token_value
          Dude::StatusLine::Spend::AnthropicToken.fetch
        end

        def fetch_usage(token)
          Dude::StatusLine::Spend::SpendCache.new.fetch do
            c = Dude::StatusLine::Spend::AnthropicSpendClient
            u = ENV['CLAUDE_ACTIVITY_URL']
            (u ? c.new(token, nil, u) : c.new(token)).fetch
          end
        end

        def ensure_daily_checkpoint_valid(month_spend)
          checkpoint = Dude::StatusLine::Spend::DailyCheckpoint.new
          return unless checkpoint_needs_update?(
            checkpoint.read, Date.today.to_s
          )

          checkpoint.write(**day_start(month_spend))
        rescue StandardError
        end

        def checkpoint_needs_update?(data, today)
          data[:date].nil? || data[:date] != today ||
            data[:month_spend_at_day_start].nil? || data[:days_left].nil?
        end

        def calculate_today_spend(month_spend,
          checkpoint = Dude::StatusLine::Spend::DailyCheckpoint.new)
          checkpoint_spent = checkpoint.read[:spent] || 0
          month_spend - checkpoint_spent
        end
      end
    end
  end
end
