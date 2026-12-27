require_relative '../../spec_helper'
require_relative '../../../lib/dude/dudes/aside'

describe Dude::Dudes::Aside do
  include RR::DSL

  let(:registry) { Object.new }
  let(:kit) { Object.new }
  let(:live) { [{ 'name' => 'dude', 'sessionId' => 'x9' }] }
  let(:rows) { { 'dude' => { 'id' => 'd1', 'home' => '/fig/dude' } } }
  let(:shared) { false }
  let(:home) { '/fig/dude1' }
  let(:done) { [] }

  before do
    stub(registry).removed { ['dude'] }
    stub(registry).removed_rows { rows }
    stub(kit).live { live }
    stub(kit).taken? { false }
    stub(kit).there? { false }
    stub(kit).move { |*names| done.push([:move, *names]) && shared }
    stub(kit).home('dude1') { home }
    stub(kit).retitle { |*names| done << [:retitle, *names] }
    stub(kit).mark_was { |*names| done << [:was, *names] }
  end

  describe '#call' do
    let(:call) { described_class.new('dude', registry, kit).call }
    let(:steps) do
      [
        [:move, 'dude', 'dude1'], [:retitle, home, 'dude', 'dude1'],
        [:was, 'dude1', 'dude']
      ]
    end

    it('gives the first free number') { expect(call).to eq('dude1') }

    it 'moves him, then changes the first lines and marks his old name' do
      expect { call }.to change { done }.to(steps)
    end

    context 'when another dude shares the home' do
      let(:shared) { true }
      let(:kept) { [:retitle, nil, 'dude', 'dude1'] }

      it 'keeps the first lines' do
        expect { call }.to change { done[1] }.to(kept)
      end
    end

    context 'when the row has no home' do
      let(:home) { nil }

      it('keeps the number') { expect(call).to eq('dude1') }
    end

    context 'when the move is refused' do
      let(:refused) { expect { call }.to raise_error(SystemExit) }

      before { stub(kit).move { raise SystemExit } }

      it 'changes nothing' do
        expect { refused }.not_to(change { done })
      end
    end
  end

  describe '.takeover' do
    let(:takeover) { described_class.takeover(registry, %w[dude], kit) }

    it 'moves a removed dude whose name a live session holds' do
      expect { takeover }.to change { done.first }.to([:move, 'dude', 'dude1'])
    end

    context 'when only his own session has the name' do
      before { live.first['sessionId'] = 'd1' }

      it('moves nobody') { expect { takeover }.not_to(change { done }) }
    end
  end

  describe '.plan' do
    let(:plan) { described_class.plan(registry, %w[dude], kit) }

    it('gives the new name') { expect(plan).to eq([%w[dude dude1]]) }

    it('changes nothing') { expect { plan }.not_to(change { done }) }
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

    it 'gives the removed names and the names they were before' do
      expect(described_class.names(registry)).to eq(%w[dude walter])
    end
  end
end
