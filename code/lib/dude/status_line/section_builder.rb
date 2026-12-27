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
        'context' => :context,
        'pomo' => :pomo,
        'usage' => :usage,
        'models' => :models,
        'account' => :account
      }.freeze

      def build(names = PIECES.keys)
        names.flat_map { |name| Array(send(PIECES.fetch(name))) }
      end

      private

      def usage
        if @account.subscription?
          [five_hours, dude_list, seven_days]
        else
          [daily_bar, monthly_bar]
        end
      end

      def context
        Dude::StatusLine::Brain::Context.new(@context_pct, @base_pct).to_s
      end

      def pomo
        Dude::Pomo::Pomo.new.to_s
      end

      def models
        Dude::StatusLine::Models.new(@session, activity, @counts).to_s
      end

      def account
        Dude::StatusLine::AccountBand.new(@account).call
      end

      def activity
        @activity_data ||= @activity || {}
      end

      def five_hours
        Dude::StatusLine::RateLimit.new(
          used_pct: @session.dig(
            'rate_limits', 'five_hour',
            'used_percentage'
          ) || 0,
          resets_at: @session.dig('rate_limits', 'five_hour', 'resets_at') || 0,
          window_len: 5 * 3600,
          emoji: '🌞',
          band: band_for('five_hour') { sun_band.call }
        ).to_s
      end

      def dude_list
        return unless @session['rate_limits']&.dig('five_hour') &&
          (data = sun_band&.dude_list_data)

        @list.new(*data).call.then { |r| r.empty? ? nil : r }
      rescue StandardError
        nil
      end

      def seven_days
        Dude::StatusLine::RateLimit.new(
          used_pct: @session.dig(
            'rate_limits', 'seven_day',
            'used_percentage'
          ) || 0,
          resets_at: @session.dig('rate_limits', 'seven_day', 'resets_at') || 0,
          window_len: 7 * 24 * 3600,
          emoji: '🌛',
          band: band_for('seven_day') { week_band }
        ).to_s
      end

      def daily_bar
        spending&.daily_bar
      end

      def monthly_bar
        spending&.monthly_bar
      end

      def spending
        return @enterprise_spend if defined?(@enterprise_spend)

        @enterprise_spend = @spend.new(@session).get
      end

      def sun_band
        @five_hour_band ||= @sun.new(@session)
      end

      def week_band
        @seven_day_band ||= @week.new(@session).call
      end

      def band_for(window)
        yield if @session.dig('rate_limits', window)
      end
    end
  end
end
