require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/aside'

describe Dude::Dudes::Aside do
  include RR::DSL

  let(:registry) { Object.new }
  let(:kit) { Object.new }
  let(:live) { [{ 'name' => 'dude', 'sessionId' => 'x9' }] }
  let(:rows) { { 'dude' => { 'id' => 'd1', 'home' => '/fig/dude' } } }

  before do
    stub(registry).removed { ['dude'] }
    stub(registry).removed_rows { rows }
    stub(kit).live { live }
    stub(kit).taken? { false }
    stub(kit).there? { false }
    stub(kit).home('dude1') { '/fig/dude1' }
  end

  def goes_aside(home, shared: false)
    mock(kit).move('dude', 'dude1') { shared }.ordered
    mock(kit).retitle(home, 'dude', 'dude1').ordered
    mock(kit).mark_was('dude1', 'dude').ordered
  end

  def no_writes
    dont_allow(kit).retitle
    dont_allow(kit).mark_was
  end

  describe '#call' do
    let(:call) { described_class.new('dude', registry, kit).call }

    context 'when the home is his own' do
      before { goes_aside('/fig/dude1') }

      it('moves, retitles and marks him') { expect(call).to eq('dude1') }
    end

    context 'when another dude shares the home' do
      before { goes_aside(nil, shared: true) }

      it('keeps the first lines') { expect(call).to eq('dude1') }
    end

    context 'when the row has no home' do
      before do
        stub(kit).home('dude1') { nil }
        goes_aside(nil)
      end

      it('gives no home to retitle') { expect(call).to eq('dude1') }
    end

    context 'when the move is refused' do
      before do
        mock(kit).move('dude', 'dude1') { raise SystemExit }
        no_writes
      end

      it('writes nothing') { expect { call }.to raise_error(SystemExit) }
    end
  end

  describe '.takeover' do
    let(:takeover) { described_class.takeover(registry, %w[dude], kit) }

    context 'when a live session holds the name' do
      before { goes_aside('/fig/dude1') }

      it('moves him') { expect(takeover).to eq([%w[dude dude1]]) }
    end

    context 'when only his own session has the name' do
      before do
        live.first['sessionId'] = 'd1'
        dont_allow(kit).move
        no_writes
      end

      it('moves nobody') { expect(takeover).to eq([]) }
    end
  end

  describe '.plan' do
    let(:plan) { described_class.plan(registry, %w[dude], kit) }

    before do
      dont_allow(kit).move
      no_writes
    end

    it('only gives the new name') { expect(plan).to eq([%w[dude dude1]]) }
  end

  describe '.free_name' do
    let(:free) { described_class.free_name('dude', registry, []) }

    before { stub(described_class::Kit).new(registry) { kit } }

    it('gives the first free number') { expect(free).to eq('dude1') }
  end

  describe '.taken?' do
    let(:taken) { described_class.taken?('dude', registry, live, folder) }
    let(:folder) { Object.new }

    before { stub(folder).path { '/fig/dude' } }

    it('is taken by another live session') { expect(taken).to be(true) }
  end

  describe '.hidden?' do
    let(:hidden) { described_class.hidden?(registry, live, live.first) }

    it('shows another live session') { expect(hidden).to be(false) }
  end

  describe '.names' do
    let(:rows) { { 'dude' => { 'was' => 'walter' }, 'fig' => {} } }
    let(:names) { described_class.names(registry) }

    it('gives the old names too') { expect(names).to eq(%w[dude walter]) }
  end
end
