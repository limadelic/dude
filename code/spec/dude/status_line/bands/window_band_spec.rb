require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/status_line/bands/window_band'

module Dude
  module StatusLine
    module Bands
      describe WindowBand do
        let(:sut) do
          described_class.new(
            session_data, window: '5h', cache: cache, registry: registry,
            staleness: staleness
          )
        end
        let(:session_data) { { 'session_name' => 'walter' } }
        let(:cache) { Object.new }
        let(:registry) { Object.new }
        let(:staleness) { Object.new }
        let(:stale) { false }
        let(:roster) do
          {
            'walter' => { 'id' => 'walter-id' },
            'donny' => { 'id' => 'donny-id' },
            'maude' => { 'id' => 'maude-id' }
          }
        end
        let(:costs) { { 'walter-id' => 30, 'donny-id' => 10, 'maude-id' => 5 } }

        before do
          stub(staleness).stale?.with_no_args { stale }
          stub(registry).roster.with_no_args { roster }
          stub(registry).dude_id(anything) { |name| roster.dig(name, 'id') }
          stub(cache).session_ids.with_no_args { costs.keys }
          stub(cache).cost('5h', anything) { |_, id| costs.fetch(id, 0) }
        end

        describe '#call' do
          context 'when the cache is stale' do
            let(:stale) { true }

            it('has no color') { expect(sut.call).to be_nil }
          end

          context 'when the dude spends nothing' do
            let(:costs) do
              { 'walter-id' => 0, 'donny-id' => 10, 'maude-id' => 10 }
            end

            it('has no color') { expect(sut.call).to be_nil }
          end

          context 'when only one dude spends' do
            let(:costs) do
              { 'walter-id' => 30, 'donny-id' => 0, 'maude-id' => 0 }
            end

            it('has no color') { expect(sut.call).to be_nil }
          end

          context 'when no dude is named' do
            let(:session_data) { { 'session_name' => 'nobody' } }

            it('has no color') { expect(sut.call).to be_nil }
          end

          context 'when the session has a custom title' do
            let(:session_data) do
              { 'type' => 'custom-title', 'customTitle' => 'walter' }
            end

            it('is yellow') { expect(sut.call).to eq(:yellow) }
          end

          context 'when the session has an agent name' do
            let(:session_data) do
              { 'type' => 'agent-name', 'agentName' => 'walter' }
            end

            it('is yellow') { expect(sut.call).to eq(:yellow) }
          end

          context 'when the custom title and the agent name differ' do
            let(:session_data) do
              { 'customTitle' => 'walter', 'agentName' => 'donny' }
            end

            it('takes the custom title') { expect(sut.call).to eq(:yellow) }
          end

          context 'when the band gives a color' do
            let(:band) { Object.new }

            before do
              stub(band).color { :yellow }
              mock(Transcript::Band).new(2.0, 3) { band }
            end

            it('has the color of the band') { expect(sut.call).to eq(:yellow) }
          end

          context 'when a session has no dude in the roster' do
            let(:costs) { super().merge('session-x' => 30) }

            before do
              current = Object.new
              stub(current).call(
                session_name: 'walter', customTitle: nil, agentName: nil
              ) { 'walter-id' }
              mock(Transcript::CurrentDude).new(registry) { current }.once
            end

            it('finds the current dude once') { sut.call }
          end

          context 'with the default registry' do
            let(:sut) do
              described_class.new(
                session_data, window: '5h', cache: cache, staleness: staleness
              )
            end

            before do
              mock(Transcript::DudeRegistry).new { registry }
              mock(registry).load
            end

            it('makes and loads the roster') { sut.call }
          end

          context 'with the default cache' do
            let(:sut) do
              described_class.new(
                session_data, window: '5h', registry: registry,
                staleness: staleness
              )
            end
            let(:store) { Object.new }

            before do
              mock(Transcript::Tally::CacheStore).new { store }
              mock(store).load(is_a(PriceTable)) { cache }
            end

            it('loads the cache it makes') { sut.call }
          end

          context 'with the default staleness check' do
            let(:sut) do
              described_class.new(
                session_data, window: '5h', cache: cache, registry: registry
              )
            end
            let(:path) { '/fixture/.claude/dude/usage_cache.json' }

            before do
              stub(Env).claude { '/fixture/.claude' }
              mock(Transcript::CacheStalenessChecker).new(path) { staleness }
            end

            it('checks the default cache') { sut.call }
          end
        end

        describe '#list_data' do
          context 'when the cache is warm' do
            let(:usage) { Object.new }
            let(:sessions) do
              {
                'walter-id' => 'walter-id',
                'donny-id' => 'donny-id',
                'maude-id' => 'maude-id'
              }
            end

            context 'with the usage' do
              before do
                mock(Transcript::DudeUsage).new(anything, anything, anything) do
                  usage
                end
              end

              it('has the usage') { expect(sut.list_data.first).to be(usage) }

              it('makes a DudeUsage') { sut.list_data }

              it('has the registry') do
                expect(sut.list_data[1]).to be(registry)
              end
            end

            context 'when the usage is made' do
              before do
                mock(Transcript::DudeUsage).new(cache, sessions, '5h') { usage }
              end

              it('makes the usage once') { 2.times { sut.list_data } }
            end

            context 'when a session has no dude in the roster' do
              let(:costs) { super().merge('session-x' => 30) }
              let(:sessions) do
                {
                  'walter-id' => 'walter-id',
                  'donny-id' => 'donny-id',
                  'maude-id' => 'maude-id',
                  'session-x' => 'walter-id'
                }
              end

              before do
                mock(Transcript::DudeUsage).new(cache, sessions, '5h') { usage }
              end

              it('maps the session to the current dude') { sut.list_data }
            end

            context 'when no dude is current' do
              let(:session_data) { { 'session_name' => 'nobody' } }
              let(:costs) { super().merge('session-x' => 30) }

              before do
                mock(Transcript::DudeUsage).new(cache, sessions, '5h') { usage }
              end

              it('leaves the session out') { sut.list_data }
            end
          end

          context 'when the cache is stale' do
            let(:stale) { true }

            it('has no list') { expect(sut.list_data).to be_nil }
          end
        end
      end
    end
  end
end
