require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/bands/sun_band'

describe Dude::StatusLine::Bands::SunBand do
  include RR::DSL

  let(:sut) { described_class.new(session, **parts) }
  let(:parts) { { cache: cache, registry: registry, staleness: staleness } }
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
  let(:session_ids) { costs.keys }

  before do
    stub(staleness).stale? { stale }
    stub(registry).roster { roster }
    stub(registry).dude_id { |name| roster.dig(name, 'id') }
    stub(cache).session_ids { session_ids }
    stub(cache).cost('5h', anything) { |_, id| costs[id] }
  end

  it('is yellow at two times the average') { expect(sut.call).to eq(:yellow) }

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

  context 'when the roster is missing' do
    let(:roster) { nil }

    it('has no color') { expect(sut.call).to be_nil }
  end

  context 'when the cache is corrupt' do
    let(:session_ids) { raise JSON::ParserError, 'bad cache' }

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
    let(:costs) { { 'session-x' => 30, 'donny-id' => 10, 'maude-id' => 5 } }

    it('is yellow for the current dude') { expect(sut.call).to eq(:yellow) }
  end

  context 'without parts' do
    let(:path) { File.expand_path('~/.claude/dude/usage_cache.json') }

    before { mock(Dude::Transcript::CacheStalenessChecker).new(path) }

    it('checks the usage cache of the home') { described_class.new(session) }
  end
end
