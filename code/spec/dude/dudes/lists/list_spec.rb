require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/list'
require_relative '../../../../lib/dude/dudes/sleep/parked'

describe Dude::Dudes::Lists::List do
  include RR::DSL

  let(:sut) do
    described_class.new(
      agents, store, registry, jobs, struck: struck, assignment: places
    )
  end
  let(:struck) { false }
  let(:places) { Object.new }
  let(:names) { sut.blocks(**query).flat_map(&:last).map(&:first) }
  let(:query) { {} }
  let(:alpha_rows) { "🐶 alpha\n  alpha.one\n  alpha.one ⑂ fork" }
  let(:agents) { Object.new }
  let(:store) { Object.new }
  let(:registry) { Object.new }
  let(:jobs) { Object.new }
  let(:assignment) { Object.new }
  let(:don) { Object.new }
  let(:don_name) { nil }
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
    mock(jobs).call { job_list }
    mock(agents).rows('--all') { live }
    stub(places).call(doms) { assignment }
    stub(assignment).dom_of { |row| dom_of[row['name']] }
    stub(Dude::Dom::Store).new { store }
    stub(store).path_of { '/fixture/zoo' }
    stub(Dude::Dom::Don).new { don }
    stub(don).name { don_name }
  end

  describe '#blocks' do
    let(:alpha) do
      [
        ['alpha.one', '  alpha.one'],
        ['alpha.one ⑂ fork', '  alpha.one ⑂ fork']
      ]
    end
    let(:gamma) { ['gamma', "  \e[1mgamma\e[0m"] }

    it 'gives each dom heading with its name and line pairs' do
      expect(sut.blocks.first).to eq(['🐶 alpha', alpha])
    end

    it 'gives the rows that map to no dom under the no dom heading' do
      expect(sut.blocks.last).to eq(['❔ no dom', [gamma]])
    end
  end

  describe '#call' do
    let(:otters) { sut.call.split("\n").grep(/otter/) }
    let(:struck_otter) { "  \e[9motter\e[0m" }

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
      let(:shown) do
        "🐶 alpha\n  \e[9malpha.one\e[0m\n❔ no dom\n  \e[9mfinch\e[0m"
      end

      it('prints it last') { expect(sut.call).to eq(shown) }
    end

    context 'when the dom of a roster dude is not there' do
      let(:doms) { [{ 'name' => 'plum', 'label' => '~/dom/plum🦚' }] }
      let(:roster) do
        {
          'finch' => {
            'type' => 'solo', 'dom' => 'ghost',
            'home' => '/fixture/loon/.claude/silos/finch'
          },
          'otter' => { 'type' => 'solo', 'dom' => 'plum' }
        }
      end
      let(:live) { [] }
      let(:shown) do
        "🦚 plum\n  \e[9motter\e[0m\n❔ no dom\n  \e[9mfinch\e[0m"
      end

      it('prints the known dom, then the unknown dom under no dom') do
        expect(sut.call).to eq(shown)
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
      let(:removed_rows) do
        { 'otter' => { 'id' => 'own', 'dom' => 'alpha', 'removed' => true } }
      end

      it 'prints it once, struck' do
        expect(otters).to eq([struck_otter])
      end
    end

    context 'when a removed dude name is live in another session' do
      let(:removed) { ['otter'] }
      let(:live) do
        [{ 'name' => 'otter', 'sessionId' => 'other', 'state' => 'idle' }]
      end
      let(:dom_of) { { 'otter' => 'alpha' } }
      let(:removed_rows) do
        { 'otter' => { 'id' => 'own', 'dom' => 'alpha', 'removed' => true } }
      end

      it 'prints that session beside the struck dude' do
        expect(otters).to contain_exactly('  otter', struck_otter)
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
      let(:removed_rows) do
        { 'otter' => { 'id' => 'own', 'dom' => 'alpha', 'removed' => true } }
      end

      it 'prints only the other session beside the struck dude' do
        expect(otters).to contain_exactly('  otter', struck_otter)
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

    context 'when a new live dude has the name of a dom' do
      let(:sut) { described_class.new(agents, store, registry, jobs) }
      let(:live) { [{ 'name' => 'delta.new', 'pid' => 4013 }] }

      it 'prints it under that dom' do
        expect(sut.call).to end_with("🌊 delta\n  \e[1mdelta.new\e[0m")
      end

      it 'leaves out a gone fork' do
        expect(sut.call).not_to include('alpha.one ⑂ fork')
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
        expect(sut.call).to end_with("🌊 delta\n  \e[1mdelta.one\e[0m")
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

      context 'when struck' do
        let(:struck) { true }

        it 'prints the gone fork in the forks view' do
          expect(sut.call(forks: true)).to include("  \e[9mecho ⑂ x\e[0m")
        end

        it 'keeps the cores' do
          expect(sut.call.split("\n")).to include("  \e[9mbeta.two\e[0m")
        end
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
        expect(sut.blocks.map(&:first)).to eq(['🎳 beta', '🌊 delta'])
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
        expect(names).to eq(['alpha', 'alpha ⑂ x'])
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
      let(:rows) { "🔴 fig\n  fig.two\nfig ⑂ feat\n  fig.one" }

      it 'prints the fork right after its parent, each with its rows' do
        expect(sut.call).to eq(rows)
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
        expect(names).to eq(['yak.k', 'ant.a'])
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
        expect(names).to eq(['b', 'b.c'])
      end
    end
  end

  describe 'with the solo type' do
    let(:lines) { sut.call('solo').split("\n") }
    let(:roster) do
      super().merge('alpha.solo' => { 'dom' => 'alpha', 'type' => 'solo' })
    end
    let(:dom_of) { super().merge('alpha.solo' => 'alpha') }

    it 'leaves out a roster core' do
      expect(lines).not_to include('  alpha.one')
    end

    it 'leaves out a roster core that is not live' do
      expect(lines).not_to include("  \e[9mbeta.two\e[0m")
    end

    it 'leaves out a live dude that is not in the roster' do
      expect(lines).not_to include("  \e[1mbeta.one\e[0m")
    end

    context 'when a dom has no rows left' do
      let(:live) { [{ 'name' => 'alpha.one', 'state' => 'idle' }] }

      it 'prints no header for it' do
        expect(lines).not_to include('🎳 beta')
      end
    end

    context 'when a roster solo is live' do
      let(:live) { [{ 'name' => 'alpha.solo', 'state' => 'idle' }] }

      it 'prints its name plain' do
        expect(lines).to include('  alpha.solo')
      end
    end

    context 'when a roster solo is not live' do
      it 'prints its name struck through' do
        expect(lines).to include("  \e[9malpha.solo\e[0m")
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

    context 'with that type' do
      let(:query) { { type: 'idol', forks: true } }

      it('keeps its forks') { expect(names).to eq(['beta.idol ⑂ kid']) }
    end

    it 'leaves out the forks of another type' do
      expect(sut.call('core', forks: true)).not_to include('beta.idol ⑂ kid')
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
        },
        'beta.kentucky' => { 'dom' => 'beta', 'type' => 'idol' }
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
        { 'name' => 'beta.dash ⑂ spark', 'state' => 'idle' },
        { 'name' => 'beta.kentucky', 'state' => 'idle' }
      ]
    end

    it 'keeps the dudes of the type with the role' do
      expect(sut.call('idol', named: 'kent')).to eq("🎳 beta\n  beta.kent")
    end

    context 'with forks and the role of the parent' do
      let(:query) { { type: 'idol', forks: true, named: 'kent' } }

      it 'keeps its forks' do
        expect(names).to eq(['beta.kent ⑂ kid'])
      end
    end

    context 'with forks and the full name of the parent' do
      let(:query) { { type: 'idol', forks: true, named: 'beta.dash' } }

      it 'keeps its forks' do
        expect(names).to eq(['beta.dash ⑂ spark'])
      end
    end
  end

  describe 'with a dom' do
    let(:beta) do
      [
        '🎳 beta', "  \e[1mbeta ⑂ y\e[0m", "  \e[1mbeta.one\e[0m",
        "  \e[9mbeta.two\e[0m"
      ]
    end
    let(:two) { ['beta.two', "  \e[9mbeta.two\e[0m"] }

    it 'prints only the block of that dom' do
      expect(sut.call(dom: 'alpha')).to eq(alpha_rows)
    end

    it 'prints the block of that dom filtered to the type' do
      expect(sut.blocks('core', dom: 'beta')).to eq([['🎳 beta', [two]]])
    end

    it 'keeps a dude with no type bold in the block of that dom' do
      expect(sut.call(dom: 'beta').split("\n")).to eq(beta)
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
      let(:struck) { true }
      let(:forks) { sut.call(forks: true, dom: 'alpha') }

      it 'keeps the gone fork of the dom in the forks view' do
        expect(forks).to include("  \e[9malpha ⑂ gone\e[0m")
      end

      it 'leaves out the gone fork of another dom in the forks view' do
        expect(forks).not_to include('beta ⑂ gone')
      end
    end
  end

  describe 'with a dom and a fork of it' do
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
    let(:rows) { "🔴 fig\n  otter ⑂ feat\nfig ⑂ feat\n  reed ⑂ feat" }

    it 'prints each row under its own dom header, and no other row' do
      expect(sut.call(dom: 'fig', groups: ['feat'])).to eq(rows)
    end

    it 'takes a glob for the fork' do
      expect(sut.call(dom: 'fig', groups: ['fe*'])).to eq(rows)
    end

    it 'prints only the block of the dom with no fork' do
      expect(sut.call(dom: 'fig')).to eq("🔴 fig\n  otter ⑂ feat")
    end

    it 'does not widen the dom to its forks with a minus fork' do
      expect(sut.call(dom: 'fig', minus: [{ groups: ['feat'] }])).to eq('')
    end
  end

  describe 'session colors' do
    let(:doms) { [{ 'name' => 'rec', 'label' => '~/dom/rec🎳' }] }
    let(:roster) do
      {
        'rec.one' => { 'dom' => 'rec', 'id' => 'sid-old' },
        'rec.gone' => { 'dom' => 'rec', 'id' => 'sid-gone' }
      }
    end
    let(:dom_of) { { 'rec.new' => 'rec' } }
    let(:live) do
      [
        { 'name' => 'rec.one', 'sessionId' => 'sid-one', 'pid' => 4002 },
        { 'name' => 'rec.new', 'sessionId' => 'sid-new', 'pid' => 4003 }
      ]
    end
    let(:job_list) do
      [
        { color: 'green', sessionId: 'sid-one' },
        { color: 'purple', sessionId: 'sid-gone' },
        { color: 'cyan', sessionId: 'sid-new' }
      ]
    end
    let(:lines) { sut.call.split("\n") }

    it 'paints a live row on the color of its session' do
      expect(lines).to include("  \e[30;42mrec.one\e[0m")
    end

    it 'strikes a gone row on the color of its last session' do
      expect(lines).to include("  \e[30;45m\e[9mrec.gone\e[0m")
    end

    it 'paints a new row bold on the color of its session' do
      expect(lines).to include("  \e[30;46m\e[1mrec.new\e[0m")
    end
  end

  describe 'with a glob' do
    it 'keeps the live rows that match' do
      expect(sut.call(globs: ['gam*'])).to eq("❔ no dom\n  \e[1mgamma\e[0m")
    end

    it 'gives nothing when no row matches' do
      expect(sut.call(globs: ['zz*'])).to eq('')
    end

    it 'keeps the rows of the type that match' do
      expect(sut.call('core', globs: ['alpha*'])).to eq(alpha_rows)
    end

    it 'leaves out the rows of another type that match' do
      expect(sut.call('idol', globs: ['alpha*'])).to eq('')
    end
  end

  describe 'with a dude name' do
    let(:fork_row) { "🐶 alpha\n  alpha.one ⑂ fork" }

    it 'keeps only the row with that name' do
      expect(sut.call(dudes: ['gamma'])).to eq("❔ no dom\n  \e[1mgamma\e[0m")
    end

    it 'keeps only the fork with that full name' do
      expect(sut.call(dudes: ['alpha.one ⑂ fork'])).to eq(fork_row)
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

    context 'with an idol' do
      let(:query) { { type: 'idol' } }
      let(:kept) { ['oak.kent', 'oak.kent ⑂ fern', 'pine.moth'] }

      it('keeps the idols and their forks') { expect(names).to eq(kept) }
    end

    context 'without an idol' do
      let(:query) { { minus: [{ type: 'idol' }] } }

      it 'leaves out the idols and their forks, keeps a row with no type' do
        expect(names).to eq(['oak.raw', 'oak.wren', 'drift'])
      end
    end

    context 'with forks' do
      let(:query) { { forks: true } }

      it('keeps the forks') { expect(names).to eq(['oak.kent ⑂ fern']) }
    end

    context 'without forks' do
      let(:query) { { minus: [{ forks: true }] } }
      let(:kept) { ['oak.kent', 'oak.raw', 'oak.wren', 'drift', 'pine.moth'] }

      it('keeps the dude a fork hangs from') { expect(names).to eq(kept) }
    end

    context 'with a dom' do
      let(:query) { { dom: 'oak' } }
      let(:kept) do
        ['oak.kent', 'oak.kent ⑂ fern', 'oak.raw', 'oak.wren', 'drift']
      end

      it('keeps the rows of the dom') { expect(names).to eq(kept) }
    end

    context 'without a dom' do
      let(:query) { { minus: [{ dom: 'oak' }] } }

      it('leaves out its rows') { expect(names).to eq(['pine.moth']) }
    end

    context 'with a named idol' do
      let(:query) { { type: 'idol', named: 'kent' } }

      it('keeps only that idol') { expect(names).to eq(['oak.kent']) }
    end

    context 'without a named idol' do
      let(:query) { { minus: [{ type: 'idol', named: 'kent' }] } }
      let(:kept) do
        ['oak.kent ⑂ fern', 'oak.raw', 'oak.wren', 'drift', 'pine.moth']
      end

      it('leaves out only that idol') { expect(names).to eq(kept) }
    end

    context 'without a dom and an idol' do
      let(:query) { { minus: [{ dom: 'oak' }, { type: 'idol' }] } }

      it('leaves out the rows of both') { expect(names).to eq([]) }
    end
  end

  describe 'with a child dom whose parent dom is left out' do
    let(:doms) do
      super() + [{ 'name' => 'alpha ⑂ x', 'label' => '~/dom/alpha ⑂ x' }]
    end
    let(:roster) do
      super().merge(
        'beta.solo' => { 'dom' => 'beta', 'type' => 'solo' },
        'x.solo' => { 'dom' => 'alpha ⑂ x', 'type' => 'solo' }
      )
    end
    let(:live) do
      super() + [
        { 'name' => 'beta.solo', 'state' => 'idle' },
        { 'name' => 'x.solo', 'state' => 'idle' }
      ]
    end
    let(:solo_names) { sut.blocks('solo').flat_map(&:last).map(&:first) }

    it('keeps the child dom in roster order when its parent has no kept row') do
      expect(solo_names).to eq(['beta.solo', 'x.solo'])
    end
  end

  describe 'with a roster dude that has no dom' do
    let(:roster) { super().merge('finch' => { 'type' => 'core' }) }
    let(:last_head) { sut.blocks('core').last.first }

    it('lists it under no dom') { expect(last_head).to eq('❔ no dom') }
  end

  describe '#counts' do
    it 'counts the rows each dom listing prints, gone cores included' do
      expect(sut.counts).to eq('beta' => 3, 'alpha' => 2, 'delta' => 0)
    end

    context 'when a fork is gone and a removed dude is live' do
      let(:listing) do
        described_class.new(crowd, store, registry, tasks, assignment: places)
      end
      let(:crowd) { Object.new }
      let(:tasks) { Object.new }
      let(:sizes) { listing.blocks.first(2).map { |_, rows| rows.size } }
      let(:roster) { super().merge('beta ⑂ gone' => gone) }
      let(:gone) { { 'dom' => 'beta', 'parent' => 'beta', 'fork' => 'gone' } }
      let(:removed) { ['otter'] }
      let(:live) { super() + [{ 'name' => 'otter' }] }
      let(:dom_of) { super().merge('otter' => 'beta') }

      before do
        stub(crowd).rows('--all') { live }
        stub(tasks).call { job_list }
      end

      it 'counts the same rows as the listing prints' do
        expect(sut.counts.values_at('alpha', 'beta')).to eq(sizes)
      end
    end

    context 'when the parentage comes from outside' do
      let(:sut) do
        described_class.new(
          agents, store, registry, jobs, parentage: family, assignment: places
        )
      end
      let(:family) { Object.new }
      let(:parentage) { Object.new }

      before do
        mock(family).call(roster) { parentage }
        stub(parentage).dom { |name| roster.dig(name, 'dom') }
        stub(parentage).fork? { false }
      end

      it 'builds the parentage one time for three rows of two doms' do
        expect(sut.counts).to eq('beta' => 3, 'alpha' => 2, 'delta' => 0)
      end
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
    it 'prints only the dom with the given name' do
      expect(sut.dons('alpha')).to eq("🐶 \e[9malpha\e[0m")
    end

    it 'leaves out the don that a minus group takes' do
      expect(sut.dons('alpha', minus: [{ dom: 'alpha' }])).to eq('')
    end

    context 'when the don is a live fork' do
      let(:marks) { { 'alpha' => { 'don' => 'alpha.one ⑂ fork' } } }
      let(:others) { "🎳 \e[9mbeta\e[0m\n🌊 \e[9mdelta\e[0m" }

      it 'leaves out only it when a minus group takes the forks' do
        expect(sut.dons(minus: [{ forks: true }])).to eq(others)
      end
    end

    context 'when the roster marks another dude as the don' do
      let(:marks) { { 'beta' => { 'don' => 'beta.two' } } }

      it 'prints the marked dude' do
        expect(sut.dons('beta')).to eq("🎳 \e[9mbeta.two\e[0m")
      end
    end

    context 'when the don has a session color' do
      let(:live) { [{ 'name' => 'beta', 'sessionId' => 's1', 'pid' => 4001 }] }
      let(:job_list) { [{ color: 'green', sessionId: 's1' }] }

      it 'prints it on its background' do
        expect(sut.dons('beta')).to eq("🎳 \e[30;42mbeta\e[0m")
      end
    end
  end

  describe 'a restored fork' do
    let(:doms) { [{ 'name' => 'plum', 'label' => '~/dom/plum🦚' }] }
    let(:roster) do
      {
        'oak' => { 'dom' => 'plum', 'type' => 'core' },
        'oak ⑂ fig' => { 'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig' }
      }
    end
    let(:live) do
      [
        {
          'name' => 'oak ⑂ fig', 'state' => 'idle', 'pid' => 4013,
          'sessionId' => 'f1'
        }
      ]
    end
    let(:struck) { true }
    let(:listed) { sut.call(forks: true) }
    let(:shown) { "🦚 plum\n  oak ⑂ fig" }

    it('lists it live') { expect(listed).to eq(shown) }

    context 'when the fork is removed' do
      let(:roster) do
        {
          'oak' => { 'dom' => 'plum', 'type' => 'core' },
          'oak ⑂ fig' => {
            'id' => 'f1', 'parent' => 'oak', 'fork' => 'fig', 'removed' => true
          }
        }
      end
      let(:shown) { "🦚 plum\n  \e[9moak ⑂ fig\e[0m" }

      it('strikes it') { expect(listed).to eq(shown) }
    end
  end

  describe 'removed dudes' do
    let(:removed) { ['otter', 'heron ⑂ kit'] }
    let(:kit) { 'heron ⑂ kit' }
    let(:plain_text) do
      [
        '🐶 alpha', '  alpha.one', '  alpha.one ⑂ fork', "  \e[9motter\e[0m",
        '🎳 beta', "  \e[1mbeta ⑂ y\e[0m", "  \e[1mbeta.one\e[0m",
        "  \e[9mbeta.two\e[0m", '❔ no dom', "  \e[1mgamma\e[0m"
      ].join("\n")
    end
    let(:removed_rows) do
      {
        'otter' => { 'id' => 'o1', 'dom' => 'alpha', 'removed' => true },
        'heron ⑂ kit' => {
          'dom' => 'alpha', 'parent' => 'heron', 'fork' => 'kit',
          'removed' => true
        }
      }
    end

    context 'when struck' do
      let(:struck) { true }
      let(:struck_text) do
        [
          '🐶 alpha', '  alpha.one', '  alpha.one ⑂ fork',
          "  \e[9m#{kit}\e[0m", "  \e[9motter\e[0m", '🎳 beta',
          "  \e[1mbeta ⑂ y\e[0m", "  \e[1mbeta.one\e[0m",
          "  \e[9mbeta.two\e[0m", '❔ no dom', "  \e[1mgamma\e[0m"
        ].join("\n")
      end
      let(:fork_text) do
        ['🐶 alpha', '  alpha.one ⑂ fork', "  \e[9m#{kit}\e[0m"].join("\n")
      end

      it('strikes the removed dude') { expect(sut.call).to eq(struck_text) }
      it('strikes the removed fork') { expect(forks).to eq(fork_text) }

      let(:forks) { sut.call(forks: true) }

      it('prints the fork once') { expect(forks.scan(kit).size).to eq(1) }

      context 'when the removed fork has no dom of its own' do
        let(:removed_rows) do
          {
            'heron' => { 'id' => 'h1', 'dom' => 'alpha', 'removed' => true },
            'heron ⑂ kit' => {
              'parent' => 'heron', 'fork' => 'kit', 'removed' => true
            }
          }
        end

        let(:dom_forks) { sut.call(forks: true, dom: 'alpha') }
        let(:shown) { "🐶 alpha\n  alpha.one ⑂ fork\n  \e[9m#{kit}\e[0m" }

        it('shows it under its parent') { expect(dom_forks).to eq(shown) }
      end

      context 'when the dom of the removed fork is unknown' do
        let(:removed_rows) do
          {
            'heron ⑂ kit' => {
              'dom' => 'ghost', 'parent' => 'heron', 'fork' => 'kit',
              'removed' => true
            }
          }
        end

        let(:listed) { sut.call(forks: true) }
        let(:shown) do
          "🐶 alpha\n  alpha.one ⑂ fork\n❔ no dom\n  \e[9m#{kit}\e[0m"
        end

        it('shows it under no dom') { expect(listed).to eq(shown) }
      end
    end

    it('strikes it in plain') { expect(sut.call).to eq(plain_text) }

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

      context 'when struck' do
        let(:struck) { true }

        it 'prints it struck, not as a live row' do
          expect(sut.call.split("\n")).to include("  \e[9motter\e[0m")
        end
      end

      it 'prints it struck in the plain view too' do
        expect(sut.call.split("\n")).to include("  \e[9motter\e[0m")
      end
    end
  end
end
