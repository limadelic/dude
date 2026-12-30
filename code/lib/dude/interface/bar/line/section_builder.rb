require_relative 'pomo_piece'
require_relative 'context'
require_relative 'models'
require_relative '../../../usage/spend/provider'
require_relative 'enterprise_spend'
require_relative '../../../usage/bands/sun'
require_relative '../../../usage/bands/moon'
require_relative '../../../claude/account'
require_relative 'account_band'
require_relative 'dude_list'

module Dude
  module Interface
    class Bar
      module Line
        class SectionBuilder
          include Usage::Bands
          Account = Claude::Account
          Provider = Usage::Spend::Provider

          def initialize(session, context_pct, base_pct, counts,
            account: Account.new(session), sun: Sun,
            week: Moon, list: DudeList,
            spend: Provider)
            @session = session
            @context_pct, @base_pct, @counts = context_pct, base_pct, counts
            @account, @sun, @week = account, sun, week
            @list, @spend = list, spend
          end

          ENTERPRISE_MARK = '🫏'

          PIECES = {
            'context' => :context,
            'pomo' => :pomo,
            'sun' => :sun,
            'moon' => :moon,
            'models' => :models,
            'account' => :account
          }.freeze

          def build(names)
            names.flat_map { |name| Array(send(PIECES[name])) }
          end

          private

          def sun
            if @account.subscription?
              [*office_mark, five_hours, dude_list]
            else
              [*office_mark, daily_bar]
            end
          end

          def moon
            @account.subscription? ? [seven_days] : [monthly_bar]
          end

          def office_mark
            ENTERPRISE_MARK if @account.enterprise?
          end

          def context
            Context.new(@context_pct, @base_pct).to_s
          end

          def pomo
            PomoPiece.new.to_s
          end

          def models
            Models.new(@session, @counts).to_s
          end

          def account
            AccountBand.new(@account).call
          end

          def five_hours
            rate_limit('five_hour', 5 * 3600, '🌞') { sun_band.call }
          end

          def dude_list
            return unless @session['rate_limits']&.dig('five_hour') &&
              (data = sun_band.list_data)

            @list.new(*data).call.then { |r| r.empty? ? nil : r }
          end

          def seven_days
            rate_limit('seven_day', 7 * 24 * 3600, '🌛') { week_band }
          end

          def rate_limit(key, window_len, emoji, &band)
            RateLimit.new(
              used_pct: @session.dig(
                'rate_limits', key, 'used_percentage'
              ) || 0,
              resets_at: @session.dig('rate_limits', key, 'resets_at') || 0,
              window_len: window_len,
              emoji: emoji,
              band: band_for(key, &band)
            ).to_s
          end

          def daily_bar
            spending&.daily_bar
          end

          def monthly_bar
            spending&.monthly_bar
          end

          def spending
            return @spending if defined?(@spending)

            data = @spend.new.get
            @spending = data && EnterpriseSpend.new(*data)
          end

          def sun_band
            @sun_band ||= @sun.new(@session)
          end

          def week_band
            @week.new(@session).call
          end

          def band_for(window)
            yield if @session.dig('rate_limits', window)
          end
        end
      end
    end
  end
end
