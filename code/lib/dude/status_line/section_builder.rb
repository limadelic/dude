require_relative '../helpers/json'
require_relative '../pomo/pomo'
require_relative 'brain/context'
require_relative 'models'
require_relative 'account'
require_relative 'rate_limit'
require_relative 'spend/enterprise_spend_provider'
require_relative 'price_table'
require_relative 'bands/sun_band'
require_relative 'bands/week_band'
require_relative 'account_band'
require_relative 'dude_list'
require_relative '../transcript/dude_usage'
require_relative '../transcript/dude_registry'
require_relative '../transcript/tally/cache_store'

module Dude
  module StatusLine
    class SectionBuilder
      def initialize(session, activity, context_pct, base_pct, counts = {},
        account: Account.new(session), sun: Bands::SunBand,
        week: Bands::WeekBand, list: DudeList,
        spend: Spend::EnterpriseSpendProvider)
        @session, @activity = session, activity
        @context_pct, @base_pct, @counts = context_pct, base_pct, counts
        @account, @sun, @week = account, sun, week
        @list, @spend = list, spend
      end

      PIECES = {
        'context' => :context_section,
        'pomo' => :pomo_section,
        'usage' => :usage_section,
        'models' => :models_section,
        'account' => :account_section
      }.freeze

      def build(names = PIECES.keys)
        names.flat_map { |name| Array(send(PIECES.fetch(name))) }
      end

      private

      def usage_section
        if @account.subscription?
          [five_hour_section, dude_list_section, seven_day_section]
        else
          [enterprise_daily_section, enterprise_monthly_section]
        end
      end

      def context_section
        Dude::StatusLine::Brain::Context.new(@context_pct, @base_pct).to_s
      end

      def pomo_section
        Dude::Pomo::Pomo.new.to_s
      end

      def models_section
        Dude::StatusLine::Models.new(@session, activity_data, @counts).to_s
      end

      def account_section
        Dude::StatusLine::AccountBand.new(@account).call
      end

      def activity_data
        @activity_data ||= @activity || {}
      end

      def five_hour_section
        Dude::StatusLine::RateLimit.new(
          used_pct: @session.dig(
            'rate_limits', 'five_hour',
            'used_percentage'
          ) || 0,
          resets_at: @session.dig('rate_limits', 'five_hour', 'resets_at') || 0,
          window_len: 5 * 3600,
          emoji: '🌞',
          band: band_if_present('five_hour') { five_hour_band.call }
        ).to_s
      end

      def dude_list_section
        return unless @session['rate_limits']&.dig('five_hour') &&
          (data = five_hour_band&.dude_list_data)

        @list.new(*data).call.then { |r| r.empty? ? nil : r }
      rescue StandardError
        nil
      end

      def seven_day_section
        Dude::StatusLine::RateLimit.new(
          used_pct: @session.dig(
            'rate_limits', 'seven_day',
            'used_percentage'
          ) || 0,
          resets_at: @session.dig('rate_limits', 'seven_day', 'resets_at') || 0,
          window_len: 7 * 24 * 3600,
          emoji: '🌛',
          band: band_if_present('seven_day') { seven_day_band }
        ).to_s
      end

      def enterprise_daily_section
        enterprise_spend&.daily_bar
      end

      def enterprise_monthly_section
        enterprise_spend&.monthly_bar
      end

      def enterprise_spend
        return @enterprise_spend if defined?(@enterprise_spend)

        @enterprise_spend = @spend.new(@session).get
      end

      def five_hour_band
        @five_hour_band ||= @sun.new(@session)
      end

      def seven_day_band
        @seven_day_band ||= @week.new(@session).call
      end

      def band_if_present(window)
        yield if @session.dig('rate_limits', window)
      end
    end
  end
end
