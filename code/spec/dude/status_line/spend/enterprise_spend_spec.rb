require_relative '../../../spec_helper'
require 'dude/status_line/spend/enterprise_spend'

module Dude
  module StatusLine
    module Spend
      describe EnterpriseSpend do
        before { stub(Env).[]('TERMINAL_EMULATOR') { nil } }

        let(:sut) do
          described_class.new(month, today, checkpoint, limit, rates: rates)
        end
        let(:default_sut) do
          described_class.new(month, today, checkpoint, limit)
        end
        let(:month) { 60.0 }
        let(:today) { 10.0 }
        let(:limit) { 200.0 }
        let(:now) { Time.new(2026, 6, 15, 12) }
        let(:reset) { Time.new(2026, 7, 1).to_i }
        let(:length) { 2_592_000 }
        let(:checkpoint) { Object.new }
        let(:rates) { Object.new }
        let(:locked) do
          { date: '2026-06-15', month_spend_at_day_start: 50.0, days_left: 15 }
        end

        before do
          stub(Clock).now { now }
          stub(Clock).today { Date.new(2026, 6, 15) }
        end

        describe '#daily_bar' do
          let(:used) { 100.0 }
          let(:midnight) { Time.new(2026, 6, 16).to_i }
          let(:day) { { resets_at: midnight, window_len: 86_400 } }

          before { stub(checkpoint).read { locked } }

          context 'with a day budget' do
            before do
              mock(rates).new(used_pct: used, emoji: '🌞', **day) { '🌞 bar' }
            end

            it('shows the day spend') { expect(sut.daily_bar).to eq('🌞 bar') }

            context 'when more is spent in the day' do
              let(:month) { 65.0 }
              let(:today) { 15.0 }
              let(:used) { 150.0 }

              it('shows a bar above 100%') do
                expect(sut.daily_bar).to eq('🌞 bar')
              end
            end

            context 'with another limit' do
              let(:limit) { 350.0 }
              let(:used) { 50.0 }

              it('takes the budget from it') do
                expect(sut.daily_bar).to eq('🌞 bar')
              end
            end

            context 'on the last day of the month' do
              let(:today) { 150.0 }

              before { locked[:days_left] = 1 }

              it('shows the day budget') do
                expect(sut.daily_bar).to eq('🌞 bar')
              end
            end
          end

          context 'with no day budget' do
            before { dont_allow(rates).new.with_any_args }

            context 'with an infinite limit' do
              let(:limit) { JSON.parse('[1e400]').first }

              it('no bar for an infinite limit') do
                expect(sut.daily_bar).to be_nil
              end
            end

            context 'when the day budget is not locked' do
              let(:locked) { {} }

              it('the day budget is not locked') do
                expect(sut.daily_bar).to be_nil
              end

              context 'when 20 is spent in a month of 70' do
                let(:month) { 70.0 }
                let(:today) { 20.0 }

                it('20 spent in a month of 70') do
                  expect(sut.daily_bar).to be_nil
                end
              end
            end

            context 'with a lock of an earlier day' do
              let(:old) { { month_spend_at_day_start: 20.0, days_left: 28 } }
              let(:locked) { { date: '2026-06-03', **old } }

              it('a lock of an earlier day') { expect(sut.daily_bar).to be_nil }
            end

            context 'with a lock that has no spend at the day start' do
              before { locked.delete(:month_spend_at_day_start) }

              it('a lock with no day-start spend') do
                expect(sut.daily_bar).to be_nil
              end
            end

            [200.0, 210.0].each do |spent|
              context "when #{spent} of the limit is spent at the day start" do
                before { locked[:month_spend_at_day_start] = spent }

                it('shows nothing') { expect(sut.daily_bar).to be_nil }
              end
            end

            context 'when no days are left' do
              before { locked[:days_left] = 0 }

              it('no days left in the month') do
                expect(sut.daily_bar).to be_nil
              end
            end
          end

          context 'without a limit' do
            before { dont_allow(rates).new.with_any_args }

            [nil, 0].each do |none|
              context "with a limit of #{none.inspect}" do
                let(:limit) { none }

                it('day, no limit') { expect(sut.daily_bar).to eq('🌞 $10.00') }
              end
            end
          end

          context 'when the month rises between two reads' do
            let(:path) { '/home/dude/.claude/status.json' }
            let(:texts) { {} }
            let(:bars) { [50.0, 60.0].map { |month| spend(month).daily_bar } }

            before do
              stub(Env).home { '/home/dude' }
              stub(Files).exist?(path) { texts.key?(path) }
              stub(Files).read(path) { texts[path] }
            end

            def spend(month)
              described_class.new(month, today, nil, limit, rates: rates)
            end

            context 'with no saved lock' do
              before do
                dont_allow(rates).new.with_any_args
                dont_allow(Files).write.with_any_args
                dont_allow(Files).rename.with_any_args
              end

              it('shows nothing in both') { expect(bars).to eq([nil, nil]) }

              it('saves no lock') { bars }
            end

            context 'with a saved lock' do
              before do
                texts[path] = JSON.generate(locked)
                mock(rates).new(used_pct: used, emoji: '🌞', **day) { '🌞 bar' }
                  .times(2)
              end

              it('shows the bar with the lock') do
                expect(bars).to eq(['🌞 bar'] * 2)
              end
            end
          end
        end

        describe '#monthly_bar' do
          let(:used) { 30.0 }
          let(:span) { { resets_at: reset, window_len: length } }

          context 'with a limit' do
            before do
              mock(rates).new(used_pct: used, emoji: '🌛', **span) { '🌛 bar' }
            end

            it('shows the month spend') do
              expect(sut.monthly_bar).to eq('🌛 bar')
            end

            context 'when it is December' do
              let(:now) { Time.new(2026, 12, 15) }
              let(:reset) { Time.new(2027, 1, 1).to_i }
              let(:length) { 2_678_400 }

              it('resets in January') { expect(sut.monthly_bar).to eq('🌛 bar') }
            end

            context 'when more of the month is spent' do
              let(:month) { 100.0 }
              let(:used) { 50.0 }

              it('shows a higher part') do
                expect(sut.monthly_bar).to eq('🌛 bar')
              end
            end

            context 'with another limit' do
              let(:limit) { 240.0 }
              let(:used) { 25.0 }

              it('shows the part of it') do
                expect(sut.monthly_bar).to eq('🌛 bar')
              end
            end
          end

          context 'without a limit' do
            before { dont_allow(rates).new.with_any_args }

            [nil, 0].each do |none|
              context "with a limit of #{none.inspect}" do
                let(:limit) { none }

                it('month, no limit') do
                  expect(sut.monthly_bar).to eq('🌛 $60.00')
                end
              end
            end

            context 'with a negative limit' do
              let(:limit) { -240.0 }

              it('a negative limit') do
                expect(sut.monthly_bar).to eq('🌛 $60.00')
              end
            end
          end
        end

        describe 'the default rate' do
          let(:bar) { default_sut.monthly_bar }

          before do
            mock(RateLimit).new(
              used_pct: 30.0, resets_at: reset, window_len: length,
              emoji: '🌛'
            ) { '🌛 bar' }
          end

          it('shows the moon of the default rate') do
            expect(bar).to eq('🌛 bar')
          end
        end

        describe 'the whole bar at noon' do
          let(:sut) { default_sut }
          let(:month) { 50.0 }
          let(:limit) { 175.0 }
          let(:green_moon) do
            "#{Format::COLORS[:green]}🌛 ███░░░░░░#{Format::COLORS[:reset]}"
          end
          let(:red_sun) do
            "#{Format::COLORS[:red]}🌞 █████████#{Format::COLORS[:reset]}"
          end

          before do
            stub(checkpoint).read { locked }
            locked[:month_spend_at_day_start] = 40.0
          end

          it('is a slow green moon') do
            expect(sut.monthly_bar).to eq(green_moon)
          end

          it('is a full red sun') { expect(sut.daily_bar).to eq(red_sun) }

          context 'when the pace of the day is medium' do
            let(:today) { 7.5 }
            let(:yellow_sun) do
              "#{Format::COLORS[:yellow]}🌞 ███████░░#{Format::COLORS[:reset]}"
            end

            it('is a yellow sun') { expect(sut.daily_bar).to eq(yellow_sun) }
          end

          context 'when the pace of the month is medium' do
            let(:month) { 140.0 }
            let(:yellow_moon) do
              "#{Format::COLORS[:yellow]}🌛 ███████░░#{Format::COLORS[:reset]}"
            end

            it('is a yellow moon') do
              expect(sut.monthly_bar).to eq(yellow_moon)
            end
          end

          context 'with a limit of 250' do
            let(:limit) { 250.0 }
            let(:moon) do
              "#{Format::COLORS[:green]}🌛 ██░░░░░░░#{Format::COLORS[:reset]}"
            end
            let(:sun) do
              "#{Format::COLORS[:green]}🌞 ████░░░░░#{Format::COLORS[:reset]}"
            end

            before { locked[:days_left] = 10 }

            it('fills the moon') { expect(sut.monthly_bar).to eq(moon) }

            it('fills the sun') { expect(sut.daily_bar).to eq(sun) }
          end
        end
      end
    end
  end
end
