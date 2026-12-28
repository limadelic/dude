require_relative '../../../spec_helper'
require 'dude/status_line/spend/enterprise_spend_provider'

module Dude
  module StatusLine
    module Spend
      describe EnterpriseSpendProvider do
        let(:checkpoint) { Object.new }
        let(:sut) { described_class.new(checkpoint:) }

        describe '#spent_today' do
          let(:spent) { sut.send(:spent_today, 50.0, checkpoint) }

          before do
            stub(checkpoint).read.with_no_args do
              { spent: 40.0, date: '2026-06-15' }
            end
          end

          it('is the month spend minus the day start') do
            expect(spent).to eq 10.0
          end
        end

        describe '#fetch_usage' do
          let(:cache) { Object.new }
          let(:client) { Object.new }
          let(:client_class) { AnthropicSpendClient }
          let(:usage) { { spend: 40.0, limit: 200.0 } }
          let(:sut) { described_class.new(cache:, checkpoint:) }
          let(:fetched) { sut.send(:fetch_usage, 'test_token') }

          before do
            stub(cache).fetch.with_no_args { |&block| block.call }
            mock(client_class).new('test_token') { client }
            stub(client).fetch.with_no_args { usage }
          end

          it('builds the client with the token only') do
            expect(fetched).to eq usage
          end
        end

        describe '#get' do
          let(:cache) { Object.new }
          let(:sut) { described_class.new(cache:, checkpoint:) }
          let(:bar) { sut.get.monthly_bar }

          before do
            stub(env).key?('DUDE_NO_KEYCHAIN') { true }
            stub(checkpoint).read.with_no_args { {} }
            dont_allow(AnthropicToken).fetch
            mock(cache).saved.with_no_args { { spend: 40.0, limit: nil } }
          end

          it('reads saved spend with no token') { expect(bar).to eq '🌛 $40.00' }

          context 'with no cache given' do
            let(:sut) { described_class.new(checkpoint:) }

            before do
              mock(SpendCache).new.with_no_args { cache }
            end

            it('gets the spend from its cache') { expect(bar).to eq '🌛 $40.00' }
          end

          context 'with no checkpoint given' do
            let(:sut) { described_class.new(cache:) }

            before do
              mock(DailyCheckpoint).new.with_no_args do
                checkpoint
              end
            end

            it('builds its own checkpoint') { expect(bar).to eq '🌛 $40.00' }
          end
        end

        describe 'with DUDE_NO_KEYCHAIN in ENV' do
          let(:cache) { Object.new }
          let(:sut) { described_class.new(cache:, checkpoint:) }
          let(:bar) { sut.get.monthly_bar }

          before do
            mock(env).key?('DUDE_NO_KEYCHAIN') { true }
            mock(cache).saved.with_no_args { { spend: 40.0, limit: nil } }
            stub(checkpoint).read.with_no_args { {} }
            dont_allow(AnthropicToken).fetch
          end

          it('reads the saved spend from ENV') { expect(bar).to eq '🌛 $40.00' }
        end

        describe 'with a spend for the day' do
          let(:cache) { Object.new }
          let(:usage) { { spend: 40.0, limit: nil } }
          let(:sut) { described_class.new(cache:, checkpoint:) }
          let(:day) do
            {
              spent: 30.0, date: '2026-06-15',
              month_spend_at_day_start: 30.0, days_left: 16
            }
          end
          let(:day_start) do
            {
              spent: 40.0, date: '2026-06-15',
              month_spend_at_day_start: 40.0, days_left: 16
            }
          end

          before do
            stub(env).key?('DUDE_NO_KEYCHAIN') { false }
            stub(clock).today.with_no_args { Date.new(2026, 6, 15) }
            stub(AnthropicToken).fetch.with_no_args do
              'test_token'
            end
            stub(cache).fetch.with_no_args { usage }
            stub(checkpoint).read.with_no_args { day }
          end

          context 'with a checkpoint of today' do
            let(:no_write) { received(checkpoint).write(**day_start).times(0) }

            before do
              stub(checkpoint).write(**day_start)
              sut.get
            end

            it('writes no checkpoint') { no_write.call }
          end

          {
            'of another day' => {
              spent: 30.0, date: '2026-06-14',
              month_spend_at_day_start: 30.0, days_left: 16
            },
            'with no month start' => {
              spent: 30.0, date: '2026-06-15', days_left: 16
            },
            'with no days left' => {
              spent: 30.0, date: '2026-06-15', month_spend_at_day_start: 30.0
            },
            'with no checkpoint yet' => {}
          }.each do |name, stale|
            context name do
              let(:day) { stale }

              before { mock(checkpoint).write(**day_start) }

              it('saves the day start') { sut.get }
            end
          end

          context 'with a limit' do
            let(:usage) { { spend: 40.0, limit: 200.0 } }
            let(:expected) { "\e[38;5;226m🌞 ████████░\e[0m" }

            before do
              stub(env).[]('TERMINAL_EMULATOR') { nil }
              stub(clock).now.with_no_args { Time.new(2026, 6, 15, 12) }
            end

            let(:bar) { sut.get.daily_bar }

            it('shows the day against the limit') { expect(bar).to eq expected }
          end
        end
      end
    end
  end
end
