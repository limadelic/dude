require_relative '../../../spec_helper'
require 'dude/usage/spend/provider'
require 'dude/usage/spend/token'
require 'dude/usage/spend/client'

module Dude
  module Usage
    module Spend
      describe Provider do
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
          let(:usage) { { spend: 40.0, limit: 200.0 } }
          let(:sut) { described_class.new(cache:, checkpoint:) }
          let(:fetched) { sut.send(:fetch_usage, 'test_token') }

          before do
            stub(cache).fetch.with_no_args { |&block| block.call }
            mock(Client).new('test_token') { client }
            stub(client).fetch.with_no_args { usage }
          end

          it('builds the client with the token only') do
            expect(fetched).to eq usage
          end
        end

        describe '#get' do
          let(:cache) { Object.new }
          let(:sut) { described_class.new(cache:, checkpoint:) }
          let(:bar) { sut.get.first }

          before do
            stub(Env).key?('DUDE_NO_KEYCHAIN') { true }
            stub(checkpoint).read.with_no_args { {} }
            dont_allow(Token).fetch
            mock(cache).saved.with_no_args { { spend: 40.0, limit: nil } }
          end

          it('reads saved spend with no token') { expect(bar).to eq 40.0 }

          context 'with no cache given' do
            let(:sut) { described_class.new(checkpoint:) }

            before do
              mock(Cache).new.with_no_args { cache }
            end

            it('gets the spend from its cache') { expect(bar).to eq 40.0 }
          end

          context 'with no checkpoint given' do
            let(:sut) { described_class.new(cache:) }

            before do
              mock(DailyCheckpoint).new.with_no_args do
                checkpoint
              end
            end

            it('builds its own checkpoint') { expect(bar).to eq 40.0 }
          end
        end

        describe 'with DUDE_NO_KEYCHAIN in ENV' do
          let(:cache) { Object.new }
          let(:sut) { described_class.new(cache:, checkpoint:) }
          let(:bar) { sut.get.first }

          before do
            mock(Env).key?('DUDE_NO_KEYCHAIN') { true }
            mock(cache).saved.with_no_args { { spend: 40.0, limit: nil } }
            stub(checkpoint).read.with_no_args { {} }
            dont_allow(Token).fetch
          end

          it('reads the saved spend from ENV') { expect(bar).to eq 40.0 }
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
            stub(Env).key?('DUDE_NO_KEYCHAIN') { false }
            stub(Clock).today.with_no_args { Date.new(2026, 6, 15) }
            stub(Token).fetch.with_no_args do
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

            it('passes the limit') { expect(sut.get.last).to eq 200.0 }
          end
        end
      end
    end
  end
end

module Dude
  module Usage
    module Spend
      describe Provider do
        before do
          stub(Env).[]('TERMINAL_EMULATOR') { nil }
          stub(Date).today.with_no_args { Date.new(2026, 6, 15) }
          stub(Env).key?('DUDE_NO_KEYCHAIN') { false }
        end

        let(:cache) { Object.new }
        let(:checkpoint) { Object.new }
        let(:day) { {} }
        let(:saved) { { spend: 12.5, limit: nil } }
        let(:saved_day) do
          {
            spent: 12.5, date: '2026-06-15', month_spend_at_day_start: 12.5,
            days_left: 16
          }
        end
        let(:sut) { described_class.new(cache:, checkpoint:) }

        describe 'under DUDE_NO_KEYCHAIN' do
          let(:expected) { [12.5, 0] }

          before do
            stub(Env).key?('DUDE_NO_KEYCHAIN') { true }
            stub(cache).saved.with_no_args { saved }
            stub(checkpoint).read.with_no_args { day }
            stub(checkpoint).write
            dont_allow(Token).fetch.with_no_args
            dont_allow(Client).new('abc')
          end

          let(:no_write) { received(checkpoint).write.with_any_args.times(0) }

          it('shows the saved day and month') do
            expect(sut.get.first(2)).to eq expected
          end

          it('writes no checkpoint') { sut.get.then { no_write.call } }

          {
            'with no cache' => nil,
            'with a cache of no spend' => { spend: nil, limit: nil }
          }.each do |name, saved_cache|
            context name do
              let(:saved) { saved_cache }

              it('has no spend') { expect(sut.get).to be_nil }
            end
          end

          context 'with a day that has no spent' do
            let(:day) do
              {
                date: Date.today.to_s,
                month_spend_at_day_start: 5,
                days_left: 10
              }
            end

            it('counts the day from zero') do
              expect(sut.get[1]).to eq 12.5
            end
          end

          context 'with a checkpoint that raises' do
            let(:day) { raise Files::Broken }

            it('has no spend') { expect(sut.get).to be_nil }
          end

          context 'with a limit' do
            let(:saved) { { spend: 12.5, limit: 100 } }

            {
              'with no status' => {},
              'with a status of yesterday' => {
                spent: 5, date: (Date.today - 1).to_s,
                month_spend_at_day_start: 5, days_left: 10
              }
            }.each do |name, status|
              context name do
                let(:day) { status }

                it('passes the limit') { expect(sut.get.last).to eq 100 }
              end
            end
          end
        end

        describe 'with a fetch that has no spend' do
          before do
            mock(Token).fetch.with_no_args { 'abc' }
            stub(cache).fetch.with_no_args { { spend: nil, limit: nil } }
            stub(checkpoint).read.with_no_args { day }
            stub(checkpoint).write
            sut.get
          end

          let(:no_write) { received(checkpoint).write.with_any_args.times(0) }

          it('saves nothing') { no_write.call }
        end

        describe 'with a checkpoint that cannot write' do
          before do
            mock(Token).fetch.with_no_args { 'abc' }
            stub(cache).fetch.with_no_args { { spend: 12.5, limit: nil } }
            stub(checkpoint).read.with_no_args { day }
            stub(checkpoint).write(**saved_day) do
              raise SystemCallError.new('no space', 28)
            end
          end

          it('still shows the month spend') do
            expect(sut.get.first).to eq 12.5
          end
        end

        describe 'with a token and a client with no spend' do
          let(:usage_client) { Object.new }

          before do
            mock(Token).fetch.with_no_args { 'abc' }
            stub(cache).fetch.with_no_args do |&block|
              block.call || { spend: nil, limit: nil }
            end
            stub(checkpoint).read.with_no_args { day }
            mock(Client).new('abc') { usage_client }
            stub(usage_client).fetch.with_no_args { nil }
          end

          it('answers no spend from the client') { expect(sut.get).to be_nil }
        end
      end
    end
  end
end
