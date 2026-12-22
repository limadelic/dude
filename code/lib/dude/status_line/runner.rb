require 'json'
require_relative '../helpers/json'
require_relative 'format'
require_relative '../pomo/pomo'
require_relative '../dudes/dudes'
require_relative 'context'
require_relative 'context_percentage'
require_relative 'models'
require_relative 'account'
require_relative 'dudes'
require_relative 'rate_limit'
require_relative 'enterprise_spend_provider'
require_relative 'price_table'
require_relative 'sun_band'
require_relative 'week_band'
require_relative 'account_band'
require_relative 'silo_list'
require_relative '../transcript/silo_usage'
require_relative '../transcript/silo_registry'
require_relative '../transcript/usage_cache_store'

module Dude
  module StatusLine
    class Runner
      include Dude::StatusLine::Format

      def initialize(json_input, activity: nil, dudes: nil, cwd: Dir.pwd)
        @session = (JSON.parse(json_input) rescue default_session)
        @activity, @dudes, @cwd = activity, dudes, cwd
      end

      def run
        dudes = create_dudes_instance
        puts build_status_line(dudes, dudes.tick)
      rescue StandardError => e
        handle_error(e)
      end

      private

      def default_session
        warn "Error parsing JSON: #{$!.message}"
        {}
      end

      def create_dudes_instance
        Dude::StatusLine::Dudes.new(
          @session, dudes_list, @cwd, context_percentage
        )
      end

      def dudes_list
        @dudes_list ||= @dudes || load_dudes
      end

      def handle_error(e)
        warn "Error: #{e.message}"
        puts "🧠 [ERROR: #{e.class}]"
      end

      def context_percentage
        @context_percentage ||= Dude::StatusLine::ContextPercentage.new(@session).value
      end

      def build_status_line(dudes_instance, base_pct)
        sections = SectionBuilder.new(
          @session, @activity,
          context_percentage, base_pct
        ).build
        [*sections.compact, dudes_instance.to_s].compact.join(' ')
      end

      def load_dudes
        Dude::Dudes::Dudes.new.all
      end
    end

    class SectionBuilder
      def initialize(session, activity, context_pct, base_pct)
        @session = session
        @activity = activity
        @context_pct = context_pct
        @base_pct = base_pct
        @account = Dude::StatusLine::Account.new(session)
      end

      def build
        if @account.subscription?
          rate_limit_sections
        else
          enterprise_sections
        end
      end

      private

      def rate_limit_sections
        [
          context_section, pomo_section, five_hour_section, silo_list_section,
          seven_day_section, models_section, account_section
        ]
      end

      def enterprise_sections
        [
          context_section, pomo_section,
          enterprise_daily_section, enterprise_monthly_section, models_section,
          account_section
        ]
      end

      def context_section
        Dude::StatusLine::Context.new(@context_pct, @base_pct).to_s
      end

      def pomo_section
        Dude::Pomo::Pomo.new.to_s
      end

      def models_section
        Dude::StatusLine::Models.new(@session, activity_data).to_s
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

      def silo_list_section
        return unless @session['rate_limits']&.dig('five_hour') &&
          (data = five_hour_band&.silo_list_data)

        Dude::StatusLine::SiloList.new(*data).call.then { |r| r.empty? ? nil : r }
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
        @enterprise_spend ||= Dude::StatusLine::EnterpriseSpendProvider.new(
          @session, token
        ).get
      end

      def token
        @memoized_token ||= Dude::StatusLine::AnthropicToken.fetch
      end

      def five_hour_band
        @five_hour_band ||= Dude::StatusLine::SunBand.new(@session)
      end

      def seven_day_band
        @seven_day_band ||= Dude::StatusLine::WeekBand.new(@session).call
      end

      def band_if_present(window)
        yield if @session.dig('rate_limits', window)
      end
    end
  end
end
