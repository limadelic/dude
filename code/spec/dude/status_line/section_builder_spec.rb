require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/section_builder'
require_relative '../../../lib/dude/status_line/spend/anthropic_token'

module Dude
  module StatusLine
    class SectionBuilder
      describe SectionBuilder do
        before { stub(env).[]('TERMINAL_EMULATOR') { nil } }

        it('marks enterprise with a donkey') { expect(office_mark).to eq '🫏' }

        let(:colors) { ink_colors }
        let(:model) { { 'id' => 'claude-opus-4-8' } }
        let(:reset_hour) { Time.now.to_i + 3600 }
        let(:reset_week) { Time.now.to_i + 86400 * 3 }
        let(:five_hour) do
          { 'used_percentage' => 41, 'resets_at' => reset_hour }
        end
        let(:seven_day) do
          { 'used_percentage' => 4, 'resets_at' => reset_week }
        end
        let(:limits) { { 'five_hour' => five_hour, 'seven_day' => seven_day } }
        let(:session) do
          {
            'context_window' => { 'used_percentage' => 41 },
            'model' => model,
            'rate_limits' => limits
          }
        end
        let(:subscribed) { true }
        let(:enterprise) { false }
        let(:office_mark) { ENTERPRISE_MARK }
        let(:mark) { '🐹' }
        let(:sun_value) { nil }
        let(:week_value) { nil }
        let(:hot) { '🧙' }
        let(:brain) { '🧠' }
        let(:models_text) { '🎭' }
        let(:tomato_text) { '🍅' }
        let(:day_bar) { 'DAY' }
        let(:month_bar) { 'MONTH' }
        let(:five_out) { '5h' }
        let(:seven_out) { '7d' }
        let(:list_data) { [dude_usage, registry] }
        let(:dude_usage) { Object.new }
        let(:registry) { Object.new }
        let(:dude_list) { Object.new.tap { |list| stub(list).call { hot } } }
        let(:sun_band) do
          Object.new.tap do |band|
            stub(band).call { sun_value }
            stub(band).list_data { list_data }
          end
        end
        let(:week_band) do
          Object.new.tap { |band| stub(band).call { week_value } }
        end
        let(:bars) do
          Object.new.tap do |bar|
            stub(bar).daily_bar { day_bar }
            stub(bar).monthly_bar { month_bar }
          end
        end
        let(:provider) { Object.new.tap { |p| stub(p).get { bars } } }
        let(:pomo) { Object.new.tap { |p| stub(p).to_s } }
        let(:models_piece) do
          Object.new.tap { |m| stub(m).to_s { models_text } }
        end
        let(:band) { Object.new.tap { |b| stub(b).call { mark } } }
        let(:account) do
          Object.new.tap do |a|
            stub(a).subscription? { subscribed }
            stub(a).enterprise? { enterprise }
          end
        end
        let(:sun) { Object.new }
        let(:week) { Object.new }
        let(:list) { Object.new }
        let(:spend) { Object.new }
        let(:token) { Object.new }
        let(:deps) do
          { account: account, sun: sun, week: week, list: list, spend: spend }
        end
        let(:builder) do
          described_class.new(session, 41, 41, {}, **deps)
        end

        let(:sun_pieces) { [bar(:green, '🌞', 4), hot, bar(:green, '🌛', 1)] }

        def cells(filled) = "#{'█' * filled}#{'░' * (9 - filled)}"

        def bar(color, emoji, filled)
          "#{colors[color]}#{emoji} #{cells(filled)}#{colors[:reset]}"
        end

        def banded(band, color, emoji, filled)
          "#{colors[band]}#{emoji} #{colors[:reset]}" \
      "#{colors[color]}#{cells(filled)}#{colors[:reset]}"
        end

        describe 'named pieces' do
          let(:piece) { builder.build(['context']) }
          let(:context_out) do
            described_class.new(session, 10, 60, {}, **deps).build(['context'])
          end
          let(:context_bar) { [bar(:green, brain, 1)] }
          let(:full_bar) { [bar(:yellow, brain, 4)] }
          let(:tomato) { Object.new.tap { |p| stub(p).to_s { tomato_text } } }
          let(:pomo_out) { builder.build(['pomo']) }

          before do
            stub(Spend).token { token }
            dont_allow(token).fetch
            dont_allow(sun).new
            dont_allow(spend).new
            dont_allow(Models).new(session, {})
            stub(Pomo::Pomo).new.with_no_args { tomato }
          end

          it('computes only the asked piece') { expect(piece).to eq(full_bar) }

          it('shows the pomo piece') { expect(pomo_out).to eq([tomato_text]) }

          it('splits context and base') do
            expect(context_out).to eq(context_bar)
          end
        end

        describe 'the whole bar' do
          let(:shown) { builder.build(%w[context pomo usage models account]) }
          let(:pieces) { builder.build(['usage']) }
          let(:usage) { pieces.join(' ') }
          let(:sun_five) do
            { 'used_percentage' => 78, 'resets_at' => reset_hour }
          end
          let(:week_56) do
            { 'used_percentage' => 56, 'resets_at' => reset_week }
          end
          let(:pinned) do
            [
              bar(:yellow, brain, 4),
              bar(:green, '🌞', 4),
              hot,
              bar(:green, '🌛', 1),
              models_text,
              mark
            ]
          end
          let(:no_list) { [pinned[1], nil, pinned[3]] }

          before do
            stub(Pomo::Pomo).new.with_no_args { pomo }
            stub(Models).new(session, {}) { models_piece }
            stub(AccountBand).new(account) { band }
            stub(sun).new(session) { sun_band }
            stub(week).new(session) { week_band }
            stub(spend).new.with_no_args { provider }
          end

          context 'on a subscription' do
            before { stub(list).new(dude_usage, registry) { dude_list } }

            it('builds the pieces in line order') do
              expect(shown).to eq(pinned)
            end

            let(:plain) { sun_pieces.join(' ') }
            let(:no_seven) do
              [bar(:green, '🌞', 4), hot, bar(:green, '🌛', 0)].join(' ')
            end

            it('hides an absent band') { expect(usage).to eq(plain) }

            context 'with the exact window lengths' do
              let(:five_rate) do
                Object.new.tap { |r| stub(r).to_s.with_no_args { five_out } }
              end
              let(:seven_rate) do
                Object.new.tap { |r| stub(r).to_s.with_no_args { seven_out } }
              end
              let(:windows) { [five_out, hot, seven_out] }

              before do
                mock(RateLimit).new(
                  used_pct: 41, resets_at: reset_hour, window_len: 18_000,
                  emoji: '🌞', band: nil
                ) { five_rate }
                mock(RateLimit).new(
                  used_pct: 4, resets_at: reset_week, window_len: 604_800,
                  emoji: '🌛', band: nil
                ) { seven_rate }
              end

              it('keeps the windows') { expect(pieces).to eq(windows) }
            end

            context 'with no account mark' do
              let(:mark) { nil }
              let(:account_out) { builder.build(['account']) }

              it('drops the account piece') { expect(account_out).to eq([]) }
            end

            context 'with no five-hour window' do
              let(:limits) { { 'seven_day' => seven_day } }
              let(:windowless) do
                [bar(:green, '🌞', 0), nil, bar(:green, '🌛', 1)].join(' ')
              end

              it('shows the windowless usage') do
                expect(usage).to eq(windowless)
              end
            end

            context 'with no seven-day window' do
              let(:limits) { { 'five_hour' => five_hour } }
              let(:week_value) { :red }

              it('hides a band with no window') do
                expect(usage).to eq(no_seven)
              end
            end

            context 'with a seven-day window with no used percentage' do
              let(:seven_day) { { 'resets_at' => reset_week } }

              it('empties the seven-day bar') { expect(usage).to eq(no_seven) }
            end

            context 'with no resets_at on the five-hour window' do
              let(:five_hour) { { 'used_percentage' => 41 } }

              it('shows the used share') { expect(usage).to eq(plain) }
            end

            context 'with a five-hour band value' do
              let(:sun_value) { :yellow }
              let(:band_five) do
                [banded(:bg_yellow, :green, '🌞', 4), hot, bar(:green, '🌛', 1)]
                  .join(' ')
              end

              it('shows the five-hour band') { expect(usage).to eq(band_five) }
            end

            context 'with a five-hour window at 78 percent' do
              let(:five_hour) { sun_five }
              let(:green_five) do
                [bar(:green, '🌞', 7), hot, bar(:green, '🌛', 1)].join(' ')
              end

              it('colors by five-hour') { expect(usage).to eq(green_five) }
            end

            context 'with a five-hour window at 85 percent with an hour left' do
              let(:five_hour) do
                { 'used_percentage' => 85, 'resets_at' => reset_hour }
              end

              let(:elapsed) do
                [bar(:yellow, '🌞', 8), hot, bar(:green, '🌛', 1)].join(' ')
              end

              it('colors by elapsed time') { expect(usage).to eq(elapsed) }
            end

            context 'with a seven-day window at 56 percent' do
              let(:seven_day) { week_56 }
              let(:green_week) do
                [bar(:green, '🌞', 4), hot, bar(:green, '🌛', 5)].join(' ')
              end

              it('colors by seven-day') { expect(usage).to eq(green_week) }
            end

            context 'with a seven-day band value' do
              let(:week_value) { :red }
              let(:red_week) do
                [bar(:green, '🌞', 4), hot, banded(:bg_red, :green, '🌛', 1)]
                  .join(' ')
              end

              it('shows the seven-day band') { expect(usage).to eq(red_week) }
            end

            context 'with no dude hot' do
              let(:hot) { '' }

              it('gives no list piece') { expect(pieces).to eq(no_list) }
            end
          end

          context 'with no dude list data' do
            before { dont_allow(list).new }

            context 'with a stale usage cache' do
              let(:list_data) { nil }

              it('asks no dude list') { expect(pieces).to eq(no_list) }
            end

            context 'with no rate limits' do
              let(:session) do
                { 'context_window' => { 'used_percentage' => 41 } }
              end
              let(:empty_pair) do
                [bar(:green, '🌞', 0), nil, bar(:green, '🌛', 0)]
              end

              it('asks no dude list') { expect(pieces).to eq(empty_pair) }
            end
          end

          context 'on enterprise' do
            let(:subscribed) { false }
            let(:enterprise) { true }
            let(:mark) { '🐰' }
            let(:session) do
              {
                'context_window' => { 'used_percentage' => 41 },
                'model' => model
              }
            end
            let(:pinned) do
              [
                bar(:yellow, brain, 4),
                office_mark,
                day_bar,
                month_bar,
                models_text,
                mark
              ]
            end

            it('builds the pieces in line order') do
              expect(shown).to eq(pinned)
            end

            context 'with no spend from the provider' do
              let(:bars) { nil }
              let(:marked) { [office_mark, nil, nil] }

              it('shows only the mark') { expect(pieces).to eq(marked) }
            end
          end
        end

        describe 'the sun band' do
          let(:pieces) { builder.build(['usage']) }
          let(:sun_week) do
            sun_pieces
          end

          before do
            stub(list).new(dude_usage, registry) { dude_list }
            stub(week).new(session) { week_band }
            mock(sun).new(session) { sun_band }.once
          end

          it('asks for the sun band once') { expect(pieces).to eq(sun_week) }
        end

        describe 'the spend provider' do
          let(:subscribed) { false }
          let(:pieces) { builder.build(['usage']) }
          let(:bars_out) { [day_bar, month_bar] }

          before { mock(spend).new.with_no_args { provider }.once }

          it('asks for the spend provider once') do
            expect(pieces).to eq(bars_out)
          end
        end

        describe 'with no roles given' do
          let(:five_bar) { bar(:green, '🌞', 4) }
          let(:seven_bar) { bar(:green, '🌛', 1) }
          let(:usage_pieces) { [five_bar, hot, seven_bar] }
          let(:without) { deps }
          let(:built) { described_class.new(session, 41, 41, {}, **without) }
          let(:usage) { built.build(['usage']) }
          let(:sun_class) { Object.new }
          let(:week_class) { Object.new }
          let(:list_class) { DudeList }
          let(:spend_class) { Object.new }
          let(:models_class) { Models }

          context 'with no account' do
            let(:without) { deps.except(:account) }

            before do
              mock(Account).new(session) { account }
              stub(sun).new(session) { sun_band }
              stub(week).new(session) { week_band }
              stub(list).new(dude_usage, registry) { dude_list }
            end

            it('uses the default account') { expect(usage).to eq(usage_pieces) }
          end

          context 'with no sun band' do
            let(:without) { deps.except(:sun) }

            before do
              stub(Bands).sun_band { sun_class }
              mock(sun_class).new(session) { sun_band }
              stub(week).new(session) { week_band }
              stub(list).new(dude_usage, registry) { dude_list }
            end

            it('takes the sun band') { expect(usage).to eq(usage_pieces) }
          end

          context 'with no week band' do
            let(:without) { deps.except(:week) }

            before do
              stub(Bands).week_band { week_class }
              mock(week_class).new(session) { week_band }
              stub(sun).new(session) { sun_band }
              stub(list).new(dude_usage, registry) { dude_list }
            end

            it('takes the week band') { expect(usage).to eq(usage_pieces) }
          end

          context 'with no dude list' do
            let(:without) { deps.except(:list) }

            before do
              mock(list_class).new(dude_usage, registry) { dude_list }
              stub(sun).new(session) { sun_band }
              stub(week).new(session) { week_band }
            end

            it('takes the dude list') { expect(usage).to eq(usage_pieces) }
          end

          context 'with no spend provider on enterprise' do
            let(:subscribed) { false }
            let(:enterprise) { true }
            let(:without) { deps.except(:spend) }
            let(:bars_pieces) do
              [
                office_mark,
                day_bar,
                month_bar
              ]
            end

            before do
              stub(Spend).enterprise { spend_class }
              mock(spend_class).new.with_no_args { provider }
            end

            it('takes the spend provider') { expect(usage).to eq(bars_pieces) }
          end

          context 'with no counts' do
            let(:models_out) { builder.build(['models']) }

            before { mock(models_class).new(session, {}) { models_piece } }

            it('gives no counts') { expect(models_out).to eq([models_text]) }
          end

          context 'with counts' do
            let(:counts) { { 'opus' => 2 } }
            let(:models_out) do
              described_class.new(session, 41, 41, counts, **deps)
                .build(['models'])
            end

            before do
              mock(models_class).new(session, counts) { models_piece }
            end

            it('passes the counts on') do
              expect(models_out).to eq([models_text])
            end
          end
        end
      end
    end
  end
end
