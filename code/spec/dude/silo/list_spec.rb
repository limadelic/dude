require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/list'

describe Dude::Silo::List do
  include RR::DSL

  let(:sut) { described_class.new(agents, store, dom_list, registry) }
  let(:agents) { Object.new }
  let(:store) { Object.new }
  let(:dom_list) { Object.new }
  let(:registry) { Object.new }
  let(:assignment) { Object.new }
  let(:doms) do
    [
      { 'name' => 'beta', 'label' => '~/dom/beta🎳' },
      { 'name' => 'alpha', 'label' => '~/dom/alpha🐶' },
      { 'name' => 'delta', 'label' => '~/dom/delta🌊' }
    ]
  end
  let(:dom_lines) { "beta  -  1  ~/dom/beta\nalpha  1  2  ~/dom/alpha" }
  let(:roster) do
    {
      'alpha.one' => { 'dom' => 'alpha', 'type' => 'core' },
      'beta.two' => { 'dom' => 'beta', 'type' => 'core' },
      'alpha.one ⑂ fork' => { 'dom' => 'alpha', 'type' => 'fork' }
    }
  end
  let(:dom_of) do
    {
      'beta.one' => 'beta',
      'delta.one' => 'delta',
      'alpha.one' => 'alpha',
      'alpha.one ⑂ fork' => 'alpha',
      'alpha ⑂ x' => 'alpha',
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
      { 'name' => 'gamma', 'state' => 'idle', 'status' => 'stale' }
    ]
  end

  before do
    stub(registry).load
    stub(registry).roster { roster }
    stub(store).load { doms }
    stub(dom_list).call(live) { dom_lines }
    mock(agents).rows('--all') { live }
    stub(Dude::Dom::Assignment).new { assignment }
    stub(assignment).dom_of { |row| dom_of[row['name']] }
  end

  describe '#call' do
    context 'when a roster silo is live' do
      it 'prints its name plain' do
        expect(sut.call.split("\n")).to include('  alpha.one')
      end
    end

    context 'when a roster silo is not live' do
      let(:live) { [{ 'name' => 'gamma', 'state' => 'idle' }] }

      it 'prints its name struck through' do
        expect(sut.call.split("\n")).to include("  \e[9mbeta.two\e[0m")
      end
    end

    context 'when a live silo is not in the roster and maps to a dom' do
      it 'prints its name bold under that dom' do
        expect(sut.call.split("\n")).to include("  \e[1mbeta.one\e[0m")
      end
    end

    context 'when a live silo is not in the roster and maps to no dom' do
      it 'prints its name bold under the no dom heading' do
        expect(sut.call.split("\n").last(2))
          .to eq(['❔ no dom', "  \e[1mgamma\e[0m"])
      end
    end

    context 'when the roster lists a dom first that doms.json lists last' do
      it 'prints the doms in roster order' do
        expect(sut.call.split("\n").first).to eq('🐶 alpha')
      end
    end

    context 'when a dom has a live silo' do
      it 'prints the dom header as its label emoji and name only' do
        expect(sut.call.split("\n")).to include('🎳 beta')
      end
    end

    context 'when a live silo maps to a dom the roster does not list' do
      let(:live) do
        [{ 'name' => 'delta.one', 'state' => 'idle', 'status' => 'stale' }]
      end

      it 'prints that dom after the roster doms' do
        expect(sut.call.split("\n").last(2))
          .to eq(['🌊 delta', "  \e[1mdelta.one\e[0m"])
      end
    end

    context 'when the roster holds a dom with only a fork' do
      let(:roster) do
        super().merge('echo ⑂ x' => { 'dom' => 'echo', 'type' => 'fork' })
      end

      it 'prints no header for that dom' do
        expect(sut.call.split("\n")).not_to include('echo')
      end
    end

    context 'when the roster holds a fork' do
      it 'skips the fork' do
        expect(sut.call).not_to include('fork')
      end
    end
  end

  describe '#solos' do
    let(:solo_lines) { "beta  1  1  ~/dom/beta\nalpha  0  0  ~/dom/alpha" }

    before { stub(dom_list).call { solo_lines } }

    it 'leaves out a silo that has a live fork' do
      expect(sut.solos.split("\n")).not_to include('  alpha.one  idle')
    end

    it 'skips a dom with no solos' do
      expect(sut.solos.split("\n")).not_to include('alpha  0  0  ~/dom/alpha')
    end

    it 'counts only the solos on each dom line' do
      mock(dom_list).call(live.last(2)) { solo_lines }

      expect(sut.solos.split("\n")).to include('beta  1  1  ~/dom/beta')
    end

    context 'when a fork has no live parent' do
      let(:live) do
        [
          { 'name' => 'alpha ⑂ x', 'state' => 'busy', 'status' => 'stale' },
          { 'name' => 'beta.one', 'state' => 'waiting', 'status' => 'stale' }
        ]
      end

      it 'leaves out the orphan fork' do
        expect(sut.solos.split("\n")).not_to include('  alpha ⑂ x  busy')
      end
    end

    context 'when a fork name only starts with a silo name' do
      let(:live) do
        [
          { 'name' => 'al ⑂ x', 'state' => 'busy', 'status' => 'stale' },
          { 'name' => 'alpha', 'state' => 'idle', 'status' => 'stale' }
        ]
      end

      it 'keeps the silo that has no fork' do
        expect(sut.solos.split("\n")).to include('  alpha  idle')
      end
    end
  end
end
