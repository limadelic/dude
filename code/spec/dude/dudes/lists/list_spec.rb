require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/list'
require_relative '../../../../lib/dude/dudes/sleep/parked'
require_relative '../../../../lib/dude/grammar/sentence'

describe Dude::Dudes::Lists::List do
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
  let(:all_doms) { marks }
  let(:removed) { [] }
  let(:removed_rows) { {} }
  let(:job_list) { [] }
  let(:parked) { Object.new }
  let(:parked_rows) { {} }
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
      {
        'name' => 'beta.one', 'state' => 'waiting', 'status' => 'stale',
        'pid' => 4010
      },
      {
        'name' => 'beta ⑂ y', 'state' => 'idle', 'status' => 'stale',
        'pid' => 4011
      },
      {
        'name' => 'gamma', 'state' => 'idle', 'status' => 'stale',
        'pid' => 4012
      }
    ]
  end

  before do
    stub(registry).roster { roster }
    stub(registry).doms { marks }
    stub(registry).all_doms { all_doms }
    stub(registry).removed { removed }
    stub(registry).known_rows { roster.merge(removed_rows) }
    stub(registry).removed_rows { removed_rows }
    stub(registry).plain_roster do
      roster.merge(removed_rows.reject { |_, row| row['fork'] })
    end
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { parked_rows }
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

  describe '#blocks' do
    it 'gives each dom heading with its name and line pairs' do
      expect(sut.blocks.first.first).to eq('🐶 alpha')
    end

    it 'gives the name of each row in the dom with its line' do
      expect(sut.blocks.first.last.map(&:first))
        .to eq(['alpha.one', 'alpha.one ⑂ fork'])
    end

    it 'gives the rows that map to no dom under the no dom heading' do
      expect(sut.blocks.last)
        .to eq(['❔ no dom', [['gamma', "  \e[1mgamma\e[0m"]]])
    end
  end

  describe '#call' do
    context 'when a roster dude is live' do
      it 'prints its name plain' do
        expect(sut.call.split("\n")).to include('  alpha.one')
      end
    end

    context 'when a roster dude is not live' do
      let(:live) { [{ 'name' => 'gamma', 'state' => 'idle' }] }

      it 'prints its name struck through' do
        expect(sut.call.split("\n")).to include("  \e[9mbeta.two\e[0m")
      end
    end

    context 'when a roster dude is off and not live' do
      let(:live) { [{ 'name' => 'gamma', 'state' => 'idle' }] }
      let(:parked_rows) { { 'beta.two' => { 'id' => 'b2', 'cwd' => '/b' } } }

      it 'prints its name plain' do
        expect(sut.call.split("\n")).to include('  beta.two')
      end
    end

    context 'when a live dude is not in the roster and maps to a dom' do
      it 'prints its name bold under that dom' do
        expect(sut.call.split("\n")).to include("  \e[1mbeta.one\e[0m")
      end
    end

    context 'when a live dude is not in the roster and maps to no dom' do
      it 'prints its name bold under the no dom heading' do
        expect(sut.call.split("\n").last(2))
          .to eq(['❔ no dom', "  \e[1mgamma\e[0m"])
      end
    end

    context 'when the roster holds a dude with no dom' do
      let(:roster) do
        {
          'finch' => {
            'type' => 'solo', 'home' => '/fixture/loon/.claude/silos/finch'
          },
          'alpha.one' => { 'dom' => 'alpha', 'type' => 'core' }
        }
      end
      let(:live) { [] }

      it 'prints it last, under the no dom heading' do
        expect(sut.call.split("\n").last(2))
          .to eq(['❔ no dom', "  \e[9mfinch\e[0m"])
      end
    end

    context 'when a removed dude is live and has no roster row' do
      let(:removed) { ['otter'] }
      let(:live) { [{ 'name' => 'otter', 'state' => 'idle' }] }
      let(:dom_of) { { 'otter' => 'alpha' } }

      it 'does not print it' do
        expect(sut.call).not_to include('otter')
      end
    end

    context 'when a removed dude is live in its own session' do
      let(:removed) { ['otter'] }
      let(:live) do
        [{ 'name' => 'otter', 'sessionId' => 'own', 'state' => 'idle' }]
      end
      let(:dom_of) { { 'otter' => 'alpha' } }

      before do
        stub(registry).removed_rows { { 'otter' => { 'id' => 'own' } } }
      end

      it 'does not print it' do
        expect(sut.call).not_to include('otter')
      end
    end

    context 'when a removed dude name is live in another session' do
      let(:removed) { ['otter'] }
      let(:live) do
        [{ 'name' => 'otter', 'sessionId' => 'other', 'state' => 'idle' }]
      end
      let(:dom_of) { { 'otter' => 'alpha' } }

      before do
        stub(registry).removed_rows { { 'otter' => { 'id' => 'own' } } }
      end

      it 'prints it' do
        expect(sut.call).to include('otter')
      end
    end

    context 'when a removed dude is live in its own session and another' do
      let(:removed) { ['otter'] }
      let(:live) do
        [
          { 'name' => 'otter', 'sessionId' => 'own', 'state' => 'idle' },
          { 'name' => 'otter', 'sessionId' => 'other', 'state' => 'idle' }
        ]
      end
      let(:dom_of) { { 'otter' => 'alpha' } }

      before do
        stub(registry).removed_rows { { 'otter' => { 'id' => 'own' } } }
      end

      it 'prints only the other session' do
        expect(sut.call.scan('otter').size).to eq(1)
      end
    end

    context 'when the roster has more than one dom' do
      it 'prints the doms in roster order' do
        expect(sut.call.split("\n").first).to eq('🐶 alpha')
      end
    end

    context 'when a dom has a live dude' do
      it 'prints the dom header as its label emoji and name only' do
        expect(sut.call.split("\n")).to include('🎳 beta')
      end
    end

    context 'when a live dude maps to a dom the roster does not list' do
      let(:live) do
        [
          {
            'name' => 'delta.one', 'state' => 'idle', 'status' => 'stale',
            'pid' => 4013
          }
        ]
      end

      it 'prints that dom after the roster doms' do
        expect(sut.call.split("\n").last(2))
          .to eq(['🌊 delta', "  \e[1mdelta.one\e[0m"])
      end
    end

    context 'when the roster holds a dom with only a gone fork' do
      let(:roster) do
        super().merge(
          'echo ⑂ x' => { 'dom' => 'echo', 'parent' => 'echo', 'fork' => 'x' }
        )
      end

      it 'leaves out the gone fork' do
        expect(sut.call.split("\n")).not_to include("  \e[9mecho ⑂ x\e[0m")
      end

      it 'prints the gone fork struck in the forks view' do
        view = described_class.new(agents, store, registry, jobs, struck: true)
        expect(view.call(forks: true).split("\n"))
          .to include("  \e[9mecho ⑂ x\e[0m")
      end

      it 'keeps the cores in the struck view' do
        view = described_class.new(agents, store, registry, jobs, struck: true)
        expect(view.call.split("\n")).to include("  \e[9mbeta.two\e[0m")
      end
    end

    context 'when a gone fork is first in the roster' do
      let(:live) { [] }
      let(:roster) do
        {
          'delta ⑂ x' => {
            'dom' => 'delta', 'parent' => 'delta', 'fork' => 'x'
          },
          'beta.two' => { 'dom' => 'beta', 'type' => 'core' },
          'delta.k' => { 'dom' => 'delta', 'type' => 'core' }
        }
      end

      it 'prints the doms in roster order without the gone fork' do
        expect(sut.call)
          .to eq(
            "🎳 beta\n  \e[9mbeta.two\e[0m\n🌊 delta\n  \e[9mdelta.k\e[0m"
          )
      end
    end

    context 'when the roster holds a live fork' do
      it 'prints it plain' do
        expect(sut.call.split("\n")).to include('  alpha.one ⑂ fork')
      end
    end

    context 'when a live fork is not in the roster' do
      it 'prints it bold' do
        expect(sut.call.split("\n")).to include("  \e[1mbeta ⑂ y\e[0m")
      end
    end

    context 'when a live fork has its parent in the dom' do
      let(:live) do
        [
          { 'name' => 'alpha ⑂ x', 'state' => 'idle', 'pid' => 4014 },
          { 'name' => 'alpha', 'state' => 'idle' }
        ]
      end
      let(:roster) { { 'alpha' => { 'dom' => 'alpha', 'type' => 'core' } } }

      it 'prints the fork right after its parent' do
        expect(sut.call(dom: 'alpha').split("\n"))
          .to eq(['🐶 alpha', '  alpha', "  \e[1malpha ⑂ x\e[0m"])
      end
    end

    context 'when a roster dom is a fork listed before its parent' do
      let(:doms) do
        [
          { 'name' => 'fig ⑂ feat', 'label' => '~/dom/fig ⑂ feat' },
          { 'name' => 'fig', 'label' => '🔴 fig' }
        ]
      end
      let(:roster) do
        {
          'fig.one' => { 'dom' => 'fig ⑂ feat', 'type' => 'core' },
          'fig.two' => { 'dom' => 'fig', 'type' => 'core' }
        }
      end
      let(:live) do
        [
          { 'name' => 'fig.one', 'state' => 'idle' },
          { 'name' => 'fig.two', 'state' => 'idle' }
        ]
      end

      it 'prints the fork right after its parent' do
        expect(sut.call.split("\n"))
          .to eq(['🔴 fig', '  fig.two', 'fig ⑂ feat', '  fig.one'])
      end
    end

    context 'when the CLAUDE.md of a dom names a don' do
      let(:don_name) { 'yak' }
      let(:doms) { [{ 'name' => 'zoo', 'label' => '~/dom/zoo🦁' }] }
      let(:roster) do
        {
          'ant.a' => { 'dom' => 'zoo', 'type' => 'core' },
          'yak.k' => { 'dom' => 'zoo', 'type' => 'core' }
        }
      end
      let(:live) { [] }

      it 'prints the rows of the don first' do
        expect(sut.call(dom: 'zoo').split("\n"))
          .to eq(['🦁 zoo', "  \e[9myak.k\e[0m", "  \e[9mant.a\e[0m"])
      end
    end

    context 'when a gone fork sits between two live rows' do
      let(:roster) do
        { 'b ⑂ z' => { 'dom' => 'alpha', 'parent' => 'b', 'fork' => 'z' } }
      end
      let(:live) do
        [
          { 'name' => 'b.c', 'state' => 'idle', 'pid' => 4015 },
          { 'name' => 'b', 'state' => 'idle', 'pid' => 4016 }
        ]
      end
      let(:dom_of) { super().merge('b' => 'alpha', 'b.c' => 'alpha') }

      it 'prints only the two live rows' do
        expect(sut.call(dom: 'alpha').split("\n"))
          .to eq(['🐶 alpha', "  \e[1mb\e[0m", "  \e[1mb.c\e[0m"])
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

    it 'leaves out a live dude that is not in the roster' do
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

  describe 'with a solo row that has no home and no dom' do
    let(:roster) { { 'wren' => { 'id' => 'w1', 'type' => 'solo' } } }
    let(:dom_of) { { 'wren' => nil } }
    let(:live) { [] }

    it 'prints it struck when it is not live' do
      expect(sut.call.split("\n")).to include("  \e[9mwren\e[0m")
    end

    context 'when it is off' do
      let(:parked_rows) { { 'wren' => { 'id' => 'w1', 'cwd' => '/w' } } }

      it 'prints its name plain' do
        expect(sut.call.split("\n")).to include('  wren')
      end
    end

    context 'when it is removed' do
      let(:roster) do
        { 'wren' => { 'id' => 'w1', 'type' => 'solo', 'removed' => true } }
      end
      let(:removed_rows) { roster }

      it 'prints its name struck through' do
        expect(sut.call.split("\n")).to include("  \e[9mwren\e[0m")
      end
    end
  end

  describe 'with no dom, one list by name' do
    let(:doms) { [] }
    let(:roster) { {} }
    let(:dom_of) { { 'dude' => nil, 'dude1' => nil, 'dude2' => nil } }
    let(:lines) { sut.call.split("\n") }

    context 'when a live dude has no row and a removed dude1 is there' do
      let(:live) do
        [{ 'name' => 'dude', 'state' => 'idle', 'pid' => 4017 }]
      end
      let(:removed_rows) do
        { 'dude1' => { 'id' => 'd1', 'type' => 'solo', 'removed' => true } }
      end

      it 'prints dude first, then the struck dude1' do
        expect(lines).to eq(["  \e[1mdude\e[0m", "  \e[9mdude1\e[0m"])
      end
    end

    context 'when a removed dude1 is there and a live dude2 has no row' do
      let(:live) do
        [{ 'name' => 'dude2', 'state' => 'idle', 'pid' => 4018 }]
      end
      let(:removed_rows) do
        { 'dude1' => { 'id' => 'd1', 'type' => 'solo', 'removed' => true } }
      end

      it 'prints the struck dude1 first, then dude2' do
        expect(lines).to eq(["  \e[9mdude1\e[0m", "  \e[1mdude2\e[0m"])
      end
    end

    context 'when two live dudes with no row come in the wrong order' do
      let(:live) do
        [
          { 'name' => 'zed', 'state' => 'idle', 'pid' => 4019 },
          { 'name' => 'amy', 'state' => 'idle', 'pid' => 4020 }
        ]
      end
      let(:dom_of) { { 'zed' => nil, 'amy' => nil } }

      it 'prints them by name' do
        expect(lines).to eq(["  \e[1mamy\e[0m", "  \e[1mzed\e[0m"])
      end
    end
  end

  describe 'with the forks filter' do
    let(:lines) { sut.call(forks: true).split("\n") }

    it 'prints a live roster fork plain' do
      expect(lines).to include('  alpha.one ⑂ fork')
    end

    it 'leaves out a live name with the mark and no roster row' do
      expect(lines).not_to include("  \e[1mbeta ⑂ y\e[0m")
    end

    it 'leaves out a dude with no type' do
      expect(lines).not_to include("  \e[1mbeta.one\e[0m")
    end

    it 'leaves out a roster core' do
      expect(lines).not_to include('  alpha.one')
    end

    context 'when a roster fork is not live' do
      let(:live) { [] }

      it 'leaves it out' do
        expect(lines).not_to include("  \e[9malpha.one ⑂ fork\e[0m")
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

    it 'leaves out a dude with no type' do
      expect(lines).not_to include("  \e[1mbeta.one\e[0m")
    end

    it 'keeps a roster fork of a core' do
      expect(lines).to include('  alpha.one ⑂ fork')
    end

    it 'leaves out a live fork not in the roster' do
      expect(lines).not_to include("  \e[1mbeta ⑂ y\e[0m")
    end
  end

  describe 'with forks of a type' do
    let(:roster) do
      super().merge(
        'beta.idol' => { 'dom' => 'beta', 'type' => 'idol' },
        'beta.idol ⑂ kid' => {
          'dom' => 'beta', 'parent' => 'beta.idol', 'fork' => 'kid'
        }
      )
    end
    let(:dom_of) { super().merge('beta.idol ⑂ kid' => 'beta') }
    let(:live) do
      super() + [{ 'name' => 'beta.idol ⑂ kid', 'state' => 'idle' }]
    end

    it 'keeps the forks of the type' do
      expect(sut.call('idol', forks: true).split("\n"))
        .to eq(["🎳 beta", "  beta.idol ⑂ kid"])
    end

    it 'leaves out the forks of another type' do
      expect(sut.call('core', forks: true).split("\n"))
        .not_to include('  beta.idol ⑂ kid')
    end

    it 'lists a fork under the type of its parent' do
      expect(sut.call('idol').split("\n")).to include('  beta.idol ⑂ kid')
    end
  end

  describe 'with a name' do
    let(:roster) do
      super().merge(
        'beta.kent' => { 'dom' => 'beta', 'type' => 'idol' },
        'beta.kent ⑂ kid' => {
          'dom' => 'beta', 'parent' => 'beta.kent', 'fork' => 'kid'
        },
        'beta.dash' => { 'dom' => 'beta', 'type' => 'idol' },
        'beta.dash ⑂ spark' => {
          'dom' => 'beta', 'parent' => 'beta.dash', 'fork' => 'spark'
        }
      )
    end
    let(:dom_of) do
      super().merge('beta.kent ⑂ kid' => 'beta', 'beta.dash ⑂ spark' => 'beta')
    end
    let(:live) do
      super() + [
        { 'name' => 'beta.kent', 'state' => 'idle' },
        { 'name' => 'beta.kent ⑂ kid', 'state' => 'idle' },
        { 'name' => 'beta.dash', 'state' => 'idle' },
        { 'name' => 'beta.dash ⑂ spark', 'state' => 'idle' }
      ]
    end

    it 'keeps the dudes of the type with the role' do
      expect(sut.call('idol', named: 'kent').split("\n"))
        .to eq(["🎳 beta", "  beta.kent"])
    end

    it 'keeps the forks of the type whose parent has the role' do
      expect(sut.call('idol', forks: true, named: 'kent').split("\n"))
        .to eq(["🎳 beta", "  beta.kent ⑂ kid"])
    end

    it 'keeps the forks of the dude with the full name' do
      expect(sut.call('idol', forks: true, named: 'beta.dash').split("\n"))
        .to eq(["🎳 beta", "  beta.dash ⑂ spark"])
    end
  end

  describe 'with a dom' do
    it 'prints only the block of that dom' do
      expect(sut.call(dom: 'alpha'))
        .to eq("🐶 alpha\n  alpha.one\n  alpha.one ⑂ fork")
    end

    it 'prints the block of that dom filtered to the type' do
      expect(sut.call('core', dom: 'beta'))
        .to eq("🎳 beta\n  \e[9mbeta.two\e[0m")
    end

    it 'keeps a dude with no type bold in the block of that dom' do
      expect(sut.call(dom: 'beta'))
        .to eq(
          "🎳 beta\n  \e[1mbeta ⑂ y\e[0m\n  \e[1mbeta.one\e[0m" \
          "\n  \e[9mbeta.two\e[0m"
        )
    end

    it 'keeps a live dude outside the roster whose cwd is in the dom' do
      expect(sut.call(dom: 'beta')).to include("  \e[1mbeta.one\e[0m")
    end

    it 'leaves out a live dude outside the roster whose cwd is elsewhere' do
      expect(sut.call(dom: 'alpha')).not_to include('beta.one')
    end

    it 'leaves out a live dude outside the roster with no dom' do
      expect(sut.call(dom: 'beta')).not_to include('gamma')
    end

    context 'when the roster holds a gone fork of each dom' do
      let(:roster) do
        super().merge(
          'alpha ⑂ gone' => {
            'dom' => 'alpha', 'parent' => 'alpha', 'fork' => 'gone'
          },
          'beta ⑂ gone' => {
            'dom' => 'beta', 'parent' => 'beta', 'fork' => 'gone'
          }
        )
      end
      let(:view) do
        described_class.new(agents, store, registry, jobs, struck: true)
      end

      it 'keeps the gone fork of the dom in the forks view' do
        expect(view.call(forks: true, dom: 'alpha'))
          .to include("  \e[9malpha ⑂ gone\e[0m")
      end

      it 'leaves out the gone fork of another dom in the forks view' do
        expect(view.call(forks: true, dom: 'alpha'))
          .not_to include('beta ⑂ gone')
      end
    end
  end

  describe 'with a dom and a fork of it from the words' do
    let(:doms) do
      [
        { 'name' => 'fig ⑂ feat', 'label' => '~/dom/fig ⑂ feat' },
        { 'name' => 'fig', 'label' => '🔴 fig' }
      ]
    end
    let(:roster) do
      {
        'otter ⑂ feat' => {
          'dom' => 'fig', 'parent' => 'otter', 'fork' => 'feat'
        },
        'reed ⑂ feat' => {
          'dom' => 'fig ⑂ feat', 'parent' => 'reed', 'fork' => 'feat'
        }
      }
    end
    let(:live) do
      [
        { 'name' => 'otter ⑂ feat', 'state' => 'idle' },
        { 'name' => 'reed ⑂ feat', 'state' => 'idle' },
        { 'name' => 'gamma', 'state' => 'idle' }
      ]
    end
    let(:selector) { Dude::Dudes::Lists::Selector.new(Dude::Grammar::Sentence.new(words).terms) }
    let(:output) do
      sut.call(**selector.options, minus: selector.minus.map(&:options))
    end

    context 'with dom and fork' do
      let(:words) { %w[dom fig fork feat] }

      it 'prints each row under its own dom header' do
        expect(output.split("\n"))
          .to eq(['🔴 fig', '  otter ⑂ feat', 'fig ⑂ feat', '  reed ⑂ feat'])
      end

      it 'leaves out a live session with no dom' do
        expect(output).not_to include('gamma')
      end
    end

    context 'with fork and dom in the other order' do
      let(:words) { %w[fork feat dom fig] }

      it 'prints each row under its own dom header' do
        expect(output.split("\n"))
          .to eq(['🔴 fig', '  otter ⑂ feat', 'fig ⑂ feat', '  reed ⑂ feat'])
      end
    end

    context 'with a fork glob' do
      let(:words) { %w[dom fig fork fe*] }

      it 'prints each row under its own dom header' do
        expect(output.split("\n"))
          .to eq(['🔴 fig', '  otter ⑂ feat', 'fig ⑂ feat', '  reed ⑂ feat'])
      end
    end

    context 'with a dom alone' do
      let(:words) { %w[dom fig] }

      it 'prints only the block of that dom' do
        expect(output.split("\n")).to eq(['🔴 fig', '  otter ⑂ feat'])
      end
    end

    context 'with a minus fork' do
      let(:words) { %w[dom fig -fork feat] }

      it 'does not widen the dom to its forks' do
        expect(output).to eq('')
      end
    end
  end

  describe 'session colors' do
    let(:doms) { [{ 'name' => 'rec', 'label' => '~/dom/rec🎳' }] }
    let(:roster) do
      {
        'rec.one' => { 'dom' => 'rec', 'type' => 'core', 'id' => 'sid-one' },
        'rec.gone' => { 'dom' => 'rec', 'type' => 'core', 'id' => 'sid-gone' }
      }
    end
    let(:dom_of) { { 'rec.one' => 'rec', 'rec ⑂ new' => 'rec' } }
    let(:live) do
      [
        {
          'name' => 'rec.one', 'sessionId' => 'sid-one', 'state' => 'idle',
          'pid' => 4002
        },
        {
          'name' => 'rec ⑂ new', 'sessionId' => 'sid-new', 'state' => 'busy',
          'pid' => 4003
        }
      ]
    end

    context 'when the color is known' do
      let(:job_list) { [{ color: 'red', sessionId: 'sid-one' }] }

      it 'gives the row its background' do
        expect(sut.call.split("\n"))
          .to include("  \e[30;48;2;255;110;110mrec.one\e[0m")
      end
    end

    context 'when the color is unknown' do
      let(:job_list) { [{ color: 'mauve', sessionId: 'sid-one' }] }

      it 'prints the row plain' do
        expect(sut.call.split("\n")).to include('  rec.one')
      end
    end

    context 'when the color is missing' do
      let(:job_list) { [{ sessionId: 'sid-one' }] }

      it 'prints the row plain' do
        expect(sut.call.split("\n")).to include('  rec.one')
      end
    end

    context 'when a gone row has a found color' do
      let(:job_list) { [{ color: 'blue', sessionId: 'sid-gone' }] }

      it 'keeps the strikethrough on top of the background' do
        expect(sut.call.split("\n"))
          .to include("  \e[30;48;2;95;175;255m\e[9mrec.gone\e[0m")
      end
    end

    context 'when a new row has a found color' do
      let(:job_list) { [{ color: 'red', sessionId: 'sid-new' }] }

      it 'keeps the bold on top of the background' do
        expect(sut.call.split("\n"))
          .to include("  \e[30;48;2;255;110;110m\e[1mrec ⑂ new\e[0m")
      end
    end

    context 'when a new row has no pid and a found color' do
      let(:live) do
        [{ 'name' => 'rec ⑂ new', 'sessionId' => 'sid-new', 'state' => 'busy' }]
      end
      let(:job_list) { [{ color: 'red', sessionId: 'sid-new' }] }

      it 'prints the row plain' do
        expect(sut.call.split("\n")).to include('  rec ⑂ new')
      end
    end

    context 'when the job matches by resumeSessionId' do
      let(:job_list) { [{ color: 'green', resumeSessionId: 'sid-new' }] }

      it 'gives the row its background' do
        expect(sut.call.split("\n"))
          .to include("  \e[30;42m\e[1mrec ⑂ new\e[0m")
      end
    end

    it 'reads the jobs one time per run' do
      sut.call
      expect(reads).to eq([:read])
    end
  end

  describe 'with name filters' do
    let(:live) do
      [
        { 'name' => 'silo ⑂ nag', 'state' => 'idle', 'pid' => 4021 },
        { 'name' => 'dude.nag', 'state' => 'idle', 'pid' => 4022 },
        { 'name' => 'elle.one', 'state' => 'idle', 'pid' => 4023 }
      ]
    end

    it 'keeps the rows that match the glob' do
      expect(sut.call(globs: ['dude*']).split("\n"))
        .to eq(["❔ no dom", "  \e[1mdude.nag\e[0m"])
    end

    it 'leaves out a row that the glob does not match' do
      expect(sut.call(globs: ['zz*'])).to eq('')
    end

    it 'keeps only the row with the exact dude name' do
      expect(sut.call(dudes: ['silo ⑂ nag']).split("\n"))
        .to eq(["❔ no dom", "  \e[1msilo ⑂ nag\e[0m"])
    end

    it 'keeps only the rows that match every filter' do
      expect(sut.call(globs: %w[*silo* *nag]).split("\n"))
        .to eq(["❔ no dom", "  \e[1msilo ⑂ nag\e[0m"])
    end
  end

  describe 'with a type and a glob' do
    it 'keeps the rows of the type that match the glob' do
      expect(sut.call('core', globs: ['alpha*']))
        .to eq("🐶 alpha\n  alpha.one\n  alpha.one ⑂ fork")
    end
  end

  describe 'with sets' do
    it 'keeps a live dude that is not in the roster' do
      expect(sut.call(sets: [['gamma']])).to include('gamma')
    end

    it 'leaves out a roster dude outside the sets' do
      expect(sut.call(sets: [['gamma']])).not_to include('alpha.one')
    end
  end

  describe 'with minus filters' do
    let(:doms) do
      [
        { 'name' => 'oak', 'label' => '~/dom/oak🌳' },
        { 'name' => 'pine', 'label' => '~/dom/pine🌲' }
      ]
    end
    let(:roster) do
      {
        'oak.kent' => { 'dom' => 'oak', 'type' => 'idol' },
        'oak.kent ⑂ fern' => {
          'dom' => 'oak', 'parent' => 'oak.kent', 'fork' => 'fern'
        },
        'oak.wren' => { 'dom' => 'oak', 'type' => 'core' },
        'oak.wren ⑂ gone' => {
          'dom' => 'oak', 'parent' => 'oak.wren', 'fork' => 'gone'
        },
        'oak.raw' => { 'dom' => 'oak' },
        'pine.moth' => { 'dom' => 'pine', 'type' => 'idol' }
      }
    end
    let(:dom_of) do
      {
        'oak.kent' => 'oak', 'oak.kent ⑂ fern' => 'oak', 'oak.wren' => 'oak',
        'oak.raw' => 'oak', 'pine.moth' => 'pine', 'drift' => 'oak'
      }
    end
    let(:live) do
      [
        { 'name' => 'oak.kent', 'state' => 'idle' },
        { 'name' => 'oak.kent ⑂ fern', 'state' => 'idle' },
        { 'name' => 'oak.wren', 'state' => 'idle' },
        { 'name' => 'oak.raw', 'state' => 'idle' },
        { 'name' => 'pine.moth', 'state' => 'idle' },
        { 'name' => 'drift', 'state' => 'idle' }
      ]
    end
    let(:everything) { rows_of(sut.call) }

    before { stub(agents).rows('--all') { live } }

    def rows_of(text)
      text.gsub(/\e\[[\d;]*m/, '').lines.grep(/\A  /).map(&:strip)
    end

    it 'leaves out an idol and its fork' do
      expect(rows_of(sut.call(minus: [{ type: 'idol' }])))
        .not_to include('oak.kent', 'oak.kent ⑂ fern')
    end

    it 'keeps a session with no type' do
      expect(rows_of(sut.call(minus: [{ type: 'idol' }])))
        .to include('oak.raw', 'drift')
    end

    it 'leaves out each fork' do
      expect(rows_of(sut.call(minus: [{ forks: true }])))
        .not_to include('oak.kent ⑂ fern')
    end

    it 'keeps the dude that a fork hangs from' do
      expect(rows_of(sut.call(minus: [{ forks: true }]))).to include('oak.kent')
    end

    it 'leaves out the rows of the dom' do
      expect(rows_of(sut.call(minus: [{ dom: 'oak' }])))
        .to eq(['pine.moth'])
    end

    it 'leaves out the rows of every minus group' do
      expect(rows_of(sut.call(minus: [{ dom: 'oak' }, { type: 'idol' }])))
        .to eq([])
    end

    it 'leaves out only the rows of the named idol' do
      expect(rows_of(sut.call(minus: [{ type: 'idol', named: 'kent' }])))
        .to include('oak.kent ⑂ fern')
    end

    shared_examples 'a minus filter that splits the rows' do
      it 'puts every row in exactly one of the two parts' do
        expect((rows_of(positive) + rows_of(taken)).sort).to eq(everything.sort)
      end
    end

    context 'when the filter is an idol' do
      let(:positive) { sut.call('idol') }
      let(:taken) { sut.call(minus: [{ type: 'idol' }]) }

      it_behaves_like 'a minus filter that splits the rows'
    end

    context 'when the filter is forks' do
      let(:positive) { sut.call(forks: true) }
      let(:taken) { sut.call(minus: [{ forks: true }]) }

      it_behaves_like 'a minus filter that splits the rows'
    end

    context 'when the filter is a dom' do
      let(:positive) { sut.call(dom: 'oak') }
      let(:taken) { sut.call(minus: [{ dom: 'oak' }]) }

      it_behaves_like 'a minus filter that splits the rows'
    end

    context 'when the filter is an idol with a name' do
      let(:positive) { sut.call('idol', named: 'kent') }
      let(:taken) { sut.call(minus: [{ type: 'idol', named: 'kent' }]) }

      it_behaves_like 'a minus filter that splits the rows'
    end
  end

  describe '#counts' do
    it 'counts the rows each dom listing prints, gone cores included' do
      expect(sut.counts).to eq('beta' => 3, 'alpha' => 2, 'delta' => 0)
    end

    it 'counts the same rows as the dom listing prints' do
      stub(agents).rows('--all') { live }
      %w[beta alpha delta].each do |dom|
        listed = sut.call(dom: dom).split("\n").drop(1).size
        expect(sut.counts[dom]).to eq(listed)
      end
    end

    it 'builds the parentage one time for all three rows' do
      mock.proxy(Dude::Dudes::Parentage).new(anything).times(1)
      sut.counts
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

    context 'when a removed dude is live' do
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
      let(:live) do
        [{ 'name' => 'beta', 'sessionId' => 'sid-beta', 'pid' => 4001 }]
      end
      let(:job_list) { [{ color: 'red', sessionId: 'sid-beta' }] }

      it 'prints the don with its background and no strikethrough' do
        expect(sut.dons.split("\n"))
          .to include("🎳 \e[30;48;2;255;110;110mbeta\e[0m")
      end
    end

    context 'when the roster marks another dude as the don' do
      let(:marks) { { 'beta' => { 'don' => 'beta.two' } } }

      it 'prints the marked dude as the don' do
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

    context 'when the don is a removed dude' do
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

    context 'when the don of a dom is a fork' do
      let(:marks) { { 'beta' => { 'don' => 'beta.two ⑂ x' } } }
      let(:roster) do
        super().merge(
          'beta.two ⑂ x' => {
            'dom' => 'beta', 'parent' => 'beta.two', 'fork' => 'x'
          }
        )
      end
      let(:live) do
        super() + [
          { 'name' => 'beta.two ⑂ x', 'state' => 'idle', 'status' => 'stale' }
        ]
      end

      it 'prints its line by default' do
        expect(sut.dons).to include('beta.two ⑂ x')
      end

      it 'prints no line for that dom when without forks' do
        expect(sut.dons(minus: [{ forks: true }]).split("\n"))
          .to eq(["🐶 \e[9malpha\e[0m", "🌊 \e[9mdelta\e[0m"])
      end
    end
  end

  describe 'removed dudes' do
    let(:removed) { ['otter', 'heron ⑂ kit'] }
    let(:removed_rows) do
      {
        'otter' => { 'id' => 'o1', 'dom' => 'alpha', 'removed' => true },
        'heron ⑂ kit' => {
          'dom' => 'alpha', 'parent' => 'heron', 'fork' => 'kit',
          'removed' => true
        }
      }
    end
    let(:view) do
      described_class.new(agents, store, registry, jobs, struck: true)
    end

    it 'prints the removed dude struck in the struck view' do
      expect(view.call.split("\n")).to include("  \e[9motter\e[0m")
    end

    it 'prints the removed fork with no id struck in the struck view' do
      expect(view.call(forks: true).split("\n"))
        .to include("  \e[9mheron ⑂ kit\e[0m")
    end

    it 'prints the removed dude struck in the plain view' do
      expect(sut.call.split("\n")).to include("  \e[9motter\e[0m")
    end

    context 'when the dom of a removed dude is removed' do
      let(:all_doms) { { 'gull' => { 'label' => '~/dom/gull🐦' } } }
      let(:removed_rows) do
        { 'kite' => { 'id' => 'k1', 'dom' => 'gull', 'removed' => true } }
      end

      it 'prints the dom block with its label' do
        expect(sut.call.split("\n")).to include('🐦 gull')
      end

      it 'prints its dude struck in the plain view' do
        expect(sut.call.split("\n")).to include("  \e[9mkite\e[0m")
      end
    end

    it 'leaves the removed fork out of the plain view' do
      expect(sut.call).not_to include('heron ⑂ kit')
    end

    context 'when the removed dude is live' do
      let(:live) do
        [{ 'name' => 'otter', 'state' => 'idle', 'sessionId' => 's1' }]
      end

      it 'prints it struck, not as a live row' do
        expect(view.call.split("\n")).to include("  \e[9motter\e[0m")
      end

      it 'prints it struck in the plain view too' do
        expect(sut.call.split("\n")).to include("  \e[9motter\e[0m")
      end
    end
  end
end
