require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/bands/sun_band'

module Dude
  module StatusLine
    module Bands
      describe SunBand do
        let(:sut) { described_class.new(session, **parts) }
        let(:parts) do
          { cache: cache, registry: registry, staleness: staleness }
        end
        let(:session) { { 'session_name' => 'walter' } }
        let(:cache) { Object.new }
        let(:registry) { Object.new }
        let(:staleness) { Object.new }
        let(:roster) do
          {
            'walter' => { 'id' => 'walter-id' },
            'donny' => { 'id' => 'donny-id' },
            'maude' => { 'id' => 'maude-id' },
            'bunny' => { 'id' => 'bunny-id' }
          }
        end
        let(:costs) { { 'walter-id' => 30, 'donny-id' => 10, 'maude-id' => 5 } }
        let(:stale) { false }

        before do
          stub(staleness).stale? { stale }
          stub(registry).roster { roster }
          stub(registry).dude_id { |name| roster.dig(name, 'id') }
          stub(cache).session_ids { costs.keys }
          stub(cache).cost('5h', anything) { |_, id| costs.fetch(id, 0) }
        end

        it('is yellow at two times the average') do
          expect(sut.call).to eq(:yellow)
        end

        context 'when the dude spends three times the average' do
          let(:costs) do
            {
              'walter-id' => 90, 'donny-id' => 10,
              'maude-id' => 10, 'bunny-id' => 10
            }
          end

          it('is red') { expect(sut.call).to eq(:red) }
        end

        context 'when the session has no name' do
          let(:session) { {} }

          it('has no color') { expect(sut.call).to be_nil }
        end

        context 'when only one dude spends' do
          let(:costs) { { 'walter-id' => 10 } }

          it('has no color') { expect(sut.call).to be_nil }
        end

        context 'when no dude spends' do
          let(:costs) { {} }

          it('has no color') { expect(sut.call).to be_nil }
        end

        context 'when the roster is empty' do
          let(:roster) { {} }

          it('has no color') { expect(sut.call).to be_nil }
        end

        context 'when the cache is stale' do
          let(:stale) { true }

          it('has no color') { expect(sut.call).to be_nil }
        end

        context 'when the session has only a custom title' do
          let(:session) { { 'customTitle' => 'walter' } }

          it('is yellow') { expect(sut.call).to eq(:yellow) }
        end

        context 'when the session has only an agent name' do
          let(:session) { { 'agentName' => 'walter' } }

          it('is yellow') { expect(sut.call).to eq(:yellow) }
        end

        context 'when a session has no dude in the roster' do
          let(:costs) do
            { 'session-x' => 30, 'donny-id' => 10, 'maude-id' => 5 }
          end

          it('is yellow for the current dude') do
            expect(sut.call).to eq(:yellow)
          end
        end

        context 'without parts' do
          let(:path) { '/fixture/.claude/dude/usage_cache.json' }

          before do
            stub(Env).claude { '/fixture/.claude' }
            mock(Transcript::CacheStalenessChecker).new(path)
          end

          it('checks the usage cache of the home') do
            described_class.new(session)
          end
        end
      end
    end
  end
end
