require_relative '../../../spec_helper'
require 'dude/status_line/spend/spend_cache'

module Dude
  module StatusLine
    module Spend
      describe SpendCache do
        let(:path) { '/h/.claude/.spend-cache.json' }
        let(:now) { Time.utc(2026, 12, 26, 10) }
        let(:sut) { described_class.new(path) }
        let(:age) { 60 }
        let(:cached) do
          {
            'updated_at' => (now - age).iso8601,
            'spend' => 25.5,
            'limit' => 250.0
          }
        end
        let(:text) { JSON.generate(cached) }
        let(:cache_value) { { spend: 25.5, limit: 250.0 } }
        let(:live) { { spend: 35.75, limit: 250.0 } }
        let(:old_value) { { spend: 20.0, limit: 250.0 } }
        let(:empty) { { spend: nil, limit: nil } }
        let(:stamp) { now.iso8601 }
        let(:usage) { sut.fetch { live } }

        def written(spend, limit)
          JSON.generate(
            'updated_at' => stamp, 'spend' => spend, 'limit' => limit
          )
        end

        before do
          stub(Clock).now { now }
          stub(Files).read(path) { text }
        end

        describe '#fetch' do
          context 'with a fresh cache' do
            let(:usage) { sut.fetch { raise 'asked' } }

            before { stub(Files).write }
            after { received(Files).write.with_any_args.times(0).call }

            it('returns the cached value') { expect(usage).to eq cache_value }
          end

          context 'with a fresh cache that has no limit' do
            let(:usage) { sut.fetch { raise 'asked' } }
            let(:cached) do
              { 'updated_at' => (now - 60).iso8601, 'spend' => 25.5 }
            end
            let(:no_limit) { { spend: 25.5, limit: nil } }

            before { stub(Files).write }
            after { received(Files).write.with_any_args.times(0).call }

            it('reads the missing limit as nil') do
              expect(usage).to eq no_limit
            end
          end

          context 'with a cache exactly 300 seconds old' do
            let(:age) { 300 }

            before { mock(Files).write(path, written(35.75, 250.0)) }

            it('a cache 300 seconds old is stale') { expect(usage).to eq live }
          end

          context 'with a stale cache' do
            let(:age) { 400 }

            before { mock(Files).write(path, written(35.75, 250.0)) }

            it('a stale cache gives the live value') do
              expect(usage).to eq live
            end
            it('stale: saves the live spend, limit and stamp') { usage }
          end

          context 'with a stale cache and a failed call' do
            let(:age) { 400 }
            let(:cached) do
              {
                'updated_at' => (now - age).iso8601,
                'spend' => 20.0,
                'limit' => 250
              }
            end
            let(:usage) { sut.fetch { nil } }

            before { mock(Files).write(path, written(20.0, 250)) }

            it('keeps the last good value') { expect(usage).to eq old_value }
            it('saves the old spend') { usage }
          end

          context 'when the cache file is missing' do
            let(:text) { raise Files::Gone }

            before { mock(Files).write(path, written(35.75, 250.0)) }

            it('no cache file reads live') { expect(usage).to eq live }
            it('no cache: saves') { usage }
          end

          context 'with no cache and a failed call' do
            let(:text) { raise Files::Gone }
            let(:usage) { sut.fetch { nil } }

            before { mock(Files).write(path, written(nil, nil)) }

            it('has no value') { expect(usage).to eq empty }
            it('saves an empty spend') { usage }
          end

          context 'with no cache and a failed call, then a second fetch' do
            let(:disk) { [] }
            let(:work) { Object.new }
            let(:twice) { 2.times { sut.fetch { work.run } } }

            before do
              stub(Files).read(path) { disk.last || raise(Files::Gone) }
              stub(Files).write(path, anything) { |_, data| disk << data }
              mock(work).run { nil }.once
            end

            it('makes no second call after a failed one') { twice }
          end

          context 'with a cache that is not JSON' do
            let(:text) { 'invalid json' }

            before { mock(Files).write(path, written(35.75, 250.0)) }

            it('a cache that is not JSON reads live') do
              expect(usage).to eq live
            end
          end

          context 'when the disk write fails' do
            let(:age) { 400 }

            before do
              mock(Files).write(path, written(35.75, 250.0)) do
                raise Files::Refused
              end
            end

            it('failed disk write reads live') { expect(usage).to eq live }
          end

          context 'with no path given' do
            let(:path) { '/fixture/.claude/.spend-cache.json' }
            let(:sut) { described_class.new(nil) }
            let(:age) { 400 }

            before do
              stub(Env).claude { '/fixture/.claude' }
              mock(Files).write(path, written(35.75, 250.0))
            end

            it('saves once to the home folder') { usage }
          end

          context 'with the default path' do
            let(:sut) { described_class.new }
            let(:age) { 400 }
            let(:home) { '/fixture/.claude/.spend-cache.json' }

            before do
              stub(Env).claude { '/fixture/.claude' }
              mock(Files).write(home, written(35.75, 250.0))
            end

            it('writes to the home folder') { expect(usage).to eq live }
          end

          context 'with the real files' do
            let(:sut) { described_class.new(path) }

            before do
              mock(Files).read(path) { raise Files::Gone }
              mock(Files).write(path, written(35.75, 250.0))
            end

            it('asks the real files') { expect(sut.fetch { live }).to eq live }
          end
        end

        describe '#saved' do
          it('returns the cache') { expect(sut.saved).to eq cache_value }

          context 'with a cache 3 days old' do
            let(:age) { 3 * 24 * 3600 }

            it('returns a 3 day cache') { expect(sut.saved).to eq cache_value }
          end

          context 'when the cache file is missing for saved' do
            let(:text) { raise Files::Gone }

            it('has nothing') { expect(sut.saved).to be_nil }
          end
        end
      end
    end
  end
end
