require_relative '../../spec_helper'
require_relative '../../../lib/dude/status_line/bands/week_band'

describe Dude::StatusLine::Bands::WeekBand do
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

  before do
    stub(staleness).stale? { stale }
    stub(registry).roster { roster }
    stub(registry).dude_id { |name| roster.dig(name, 'id') }
    stub(cache).session_ids { costs.keys }
    stub(cache).cost('7d', anything) { |_, id| costs.fetch(id, 0) }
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

  context 'when only one dude spends' do
    let(:costs) { { 'walter-id' => 10 } }

    it('has no color') { expect(sut.call).to be_nil }
  end

  context 'when the cache is warm' do
    let(:usage) { Object.new }

    before do
      mock(Dude::Transcript::DudeUsage).new(cache, anything, '7d') { usage }
    end

    it('reads the week window') { sut.list_data }
  end
end
