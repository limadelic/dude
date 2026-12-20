require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/list'

describe Dude::Silo::List do
  include RR::DSL

  let(:sut) { described_class.new(agents, store, registry, jobs) }
  let(:agents) { Object.new }
  let(:store) { Object.new }
  let(:registry) { Object.new }
  let(:jobs) { Object.new }
  let(:assignment) { Object.new }
  let(:don) { Object.new }
  let(:don_name) { nil }
  let(:reads) { [] }
  let(:marks) { {} }
  let(:removed) { [] }
  let(:job_list) { [] }
  let(:doms) do
    [
      { 'name' => 'beta', 'label' => '~/dom/beta🎳' },
      { 'name' => 'alpha', 'label' => '~/dom/alpha🐶' },
      { 'name' => 'delta', 'label' => '~/dom/delta🌊' }
    ]
  end
  let(:roster) do
    {
      'alpha.one' => { 'dom' => 'alpha', 'type' => 'core' },
      'beta.two' => { 'dom' => 'beta', 'type' => 'core' },
      'alpha.one ⑂ fork' => {
        'dom' => 'alpha', 'parent' => 'alpha.one', 'fork' => 'fork'
      }
    }
  end
  let(:dom_of) do
    {
      'beta.one' => 'beta',
      'delta.one' => 'delta',
      'alpha.one' => 'alpha',
      'alpha.one ⑂ fork' => 'alpha',
      'alpha ⑂ x' => 'alpha',
      'beta ⑂ y' => 'beta',
      'gamma' => nil
    }
  end
  let(:live) do
    [
      { 'name' => 'alpha.one', 'state' => 'idle', 'status' => 'stale' },
      {
        'name' => 'alpha.one ⑂ fork', 'state' => 'busy', 'status' => 'stale'
      },
      { 'name' => 'beta.one', 'state' => 'waiting', 'status' => 'stale' },
      { 'name' => 'beta ⑂ y', 'state' => 'idle', 'status' => 'stale' },
      { 'name' => 'gamma', 'state' => 'idle', 'status' => 'stale' }
    ]
  end

  before do
    stub(registry).roster { roster }
    stub(registry).doms { marks }
    stub(registry).removed { removed }
    stub(store).load { doms }
    stub(jobs).call do
      reads << :read
      job_list
    end
    mock(agents).rows('--all') { live }
    stub(Dude::Dom::Assignment).new { assignment }
    stub(assignment).dom_of { |row| dom_of[row['name']] }
    stub(Dude::Dom::Store).new { store }
    stub(store).path_of { '/fixture/zoo' }
    stub(Dude::Dom::Don).new { don }
    stub(don).name { don_name }
  end

  describe '#counts' do
    it 'counts the rows each dom listing prints, gone cores included' do
      expect(sut.counts).to eq('beta' => 3, 'alpha' => 2, 'delta' => 0)
    end

    it 'reads the jobs one time for all doms' do
      sut.counts
      expect(reads).to eq([:read])
    end

    context 'when a roster fork is gone' do
      let(:live) { [{ 'name' => 'alpha.one', 'state' => 'idle' }] }

      it 'does not count it' do
        expect(sut.counts['alpha']).to eq(1)
      end
    end

    context 'when a removed silo is live' do
      let(:removed) { ['otter'] }
      let(:roster) { {} }
      let(:doms) { [{ 'name' => 'plum', 'label' => '~/dom/plum🍑' }] }
      let(:live) { [{ 'name' => 'otter', 'state' => 'idle' }] }
      let(:dom_of) { { 'otter' => 'plum' } }

      it 'does not count it' do
        expect(sut.counts).to eq('plum' => 0)
      end
    end
  end

  describe '#dons' do
    it 'prints each dom emoji and its struck don, in dom order' do
      expect(sut.dons.split("\n"))
        .to eq(
          ["🎳 \e[9mbeta\e[0m", "🐶 \e[9malpha\e[0m", "🌊 \e[9mdelta\e[0m"]
        )
    end

    context 'when the don is live with a session color' do
      let(:live) { [{ 'name' => 'beta', 'sessionId' => 'sid-beta' }] }
      let(:job_list) { [{ color: 'red', sessionId: 'sid-beta' }] }

      it 'prints the don with its background and no strikethrough' do
        expect(sut.dons.split("\n"))
          .to include("🎳 \e[30;48;2;255;110;110mbeta\e[0m")
      end
    end

    context 'when silos.json marks another silo as the don' do
      let(:marks) { { 'beta' => { 'don' => 'beta.two' } } }

      it 'prints the marked silo as the don' do
        expect(sut.dons.split("\n")).to include("🎳 \e[9mbeta.two\e[0m")
      end
    end

    context 'when the don is a gone fork' do
      let(:marks) { { 'beta' => { 'don' => 'beta.two' } } }
      let(:roster) do
        super().merge(
          'beta.two' => { 'dom' => 'beta', 'parent' => 'beta', 'fork' => 'two' }
        )
      end

      it 'prints no line for that dom' do
        expect(sut.dons.split("\n"))
          .to eq(["🐶 \e[9malpha\e[0m", "🌊 \e[9mdelta\e[0m"])
      end
    end

    context 'when a gone don has a recorded color' do
      let(:marks) { { 'beta' => { 'don' => 'beta.two' } } }
      let(:roster) do
        super().merge(
          'beta.two' => {
            'dom' => 'beta', 'type' => 'core', 'id' => 'sid-gone'
          }
        )
      end
      let(:job_list) { [{ color: 'red', sessionId: 'sid-gone' }] }

      it 'paints it struck on the background, as its dom row' do
        expect(sut.dons.split("\n"))
          .to include("🎳 \e[30;48;2;255;110;110m\e[9mbeta.two\e[0m")
      end
    end

    context 'when the don is a removed silo' do
      let(:removed) { ['beta.two'] }
      let(:marks) { { 'beta' => { 'don' => 'beta.two' } } }
      let(:roster) { super().except('beta.two') }

      it 'prints no line for that dom' do
        expect(sut.dons.split("\n"))
          .to eq(["🐶 \e[9malpha\e[0m", "🌊 \e[9mdelta\e[0m"])
      end
    end

    context 'when a dom name is given' do
      it 'prints only that dom' do
        expect(sut.dons('alpha')).to eq("🐶 \e[9malpha\e[0m")
      end
    end
  end
end
