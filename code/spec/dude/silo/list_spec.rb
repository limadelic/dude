require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/list'

describe Dude::Silo::List do
  include RR::DSL

  let(:sut) { described_class.new(agents, store, registry) }
  let(:agents) { Object.new }
  let(:store) { Object.new }
  let(:registry) { Object.new }
  let(:assignment) { Object.new }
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
    stub(registry).load
    stub(registry).roster { roster }
    stub(store).load { doms }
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

    context 'when a live fork is not in the roster' do
      it 'skips it' do
        expect(sut.call.split("\n")).not_to include("  \e[1mbeta ⑂ y\e[0m")
      end
    end
  end

  describe 'with the solo type' do
    let(:roster) do
      super().merge('alpha.solo' => { 'dom' => 'alpha', 'type' => 'solo' })
    end
    let(:dom_of) { super().merge('alpha.solo' => 'alpha') }

    it 'leaves out a roster core' do
      expect(sut.call('solo').split("\n")).not_to include('  alpha.one')
    end

    it 'leaves out a roster core that is not live' do
      expect(sut.call('solo').split("\n"))
        .not_to include("  \e[9mbeta.two\e[0m")
    end

    it 'leaves out a live silo that is not in the roster' do
      expect(sut.call('solo').split("\n"))
        .not_to include("  \e[1mbeta.one\e[0m")
    end

    context 'when a dom has no rows left' do
      let(:live) { [{ 'name' => 'alpha.one', 'state' => 'idle' }] }

      it 'prints no header for it' do
        expect(sut.call('solo').split("\n")).not_to include('🎳 beta')
      end
    end

    context 'when a roster solo is live' do
      let(:live) { [{ 'name' => 'alpha.solo', 'state' => 'idle' }] }

      it 'prints its name plain' do
        expect(sut.call('solo').split("\n")).to include('  alpha.solo')
      end
    end

    context 'when a roster solo is not live' do
      it 'prints its name struck through' do
        expect(sut.call('solo').split("\n"))
          .to include("  \e[9malpha.solo\e[0m")
      end
    end
  end

  describe 'with the fork type' do
    let(:lines) { sut.call('fork').split("\n") }

    it 'prints a live roster fork plain' do
      expect(lines).to include('  alpha.one ⑂ fork')
    end

    it 'prints a live fork not in the roster bold' do
      expect(lines).to include("  \e[1mbeta ⑂ y\e[0m")
    end

    it 'leaves out a silo with no type' do
      expect(lines).not_to include("  \e[1mbeta.one\e[0m")
    end

    it 'leaves out a roster core' do
      expect(lines).not_to include('  alpha.one')
    end

    context 'when a roster fork is not live' do
      let(:live) { [] }

      it 'prints its name struck through' do
        expect(lines).to include("  \e[9malpha.one ⑂ fork\e[0m")
      end
    end
  end

  describe 'with the core type' do
    let(:lines) { sut.call('core').split("\n") }

    it 'prints a live roster core plain' do
      expect(lines).to include('  alpha.one')
    end

    it 'prints a roster core that is not live struck through' do
      expect(lines).to include("  \e[9mbeta.two\e[0m")
    end

    it 'leaves out a silo with no type' do
      expect(lines).not_to include("  \e[1mbeta.one\e[0m")
    end

    it 'leaves out a roster fork' do
      expect(lines).not_to include('  alpha.one ⑂ fork')
    end
  end

  describe 'with a dom' do
    it 'prints only the block of that dom' do
      expect(sut.call(dom: 'alpha')).to eq("🐶 alpha\n  alpha.one")
    end

    it 'prints the block of that dom filtered to the type' do
      expect(sut.call('core', dom: 'beta'))
        .to eq("🎳 beta\n  \e[9mbeta.two\e[0m")
    end

    it 'keeps a silo with no type bold in the block of that dom' do
      expect(sut.call(dom: 'beta'))
        .to eq("🎳 beta\n  \e[9mbeta.two\e[0m\n  \e[1mbeta.one\e[0m")
    end
  end
end
