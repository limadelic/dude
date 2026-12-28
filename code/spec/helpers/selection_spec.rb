require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/selection'
require_relative '../../lib/dude/loops/nag_list'
require_relative '../../lib/dude/loops/list'
require_relative '../../lib/dude/dudes/lists/colored'

describe Dude::Helpers::Selection do
  include RR::DSL

  let(:sut) { described_class.new(*args, renderer: renderer) }
  let(:args) { [words, registry, sources] }
  let(:words) { %w[dom rec forks] }
  let(:registry) { Object.new }
  let(:store) { Object.new }
  let(:agents) { Object.new }
  let(:parked) { Object.new }
  let(:renderer) { Object.new }
  let(:dude_list) { Object.new }
  let(:listing) { '' }
  let(:nags) { Object.new }
  let(:loops) { Object.new }
  let(:sources) { { 'nags' => nags, 'loops' => loops } }
  let(:waiting) { [['rec.one', '1h', 'waits', '/fixture/a/state.json', true]] }
  let(:looping) { [['gamma', 'Every hour', 'beat', 'c7e638ea', 'sess']] }
  let(:roster_rows) do
    {
      'rec.one' => { 'parent' => 'sun.one', 'fork' => 'one' },
      'sun.one' => { 'type' => 'core' }
    }
  end

  before do
    stub(registry).roster { roster_rows }
    stub(registry).removed { [] }
    stub(registry).known { ['rec.one', 'sun.one'] }
    stub(registry).known_rows { roster_rows }
    stub(store).verify!
    stub(store).verify!('nope') { raise Dude::Refusal, 'unknown dom: nope' }
    stub(Dude::Dom::Store).new { store }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [{ 'name' => 'nag' }] }
    stub(Dude::Dudes::Sleep::Parked).new { parked }
    stub(parked).read { {} }
    stub(renderer).new { dude_list }
    stub(dude_list).call { listing }
    stub(nags).names { waiting.map(&:first) }
    stub(loops).names { looping.map(&:first) }
  end

  describe 'fork globs through the words' do
    let(:roster_rows) do
      super().merge(
        'otter ⑂ feat' => {
          'dom' => 'sun', 'parent' => 'otter', 'fork' => 'feat'
        },
        'otter' => { 'dom' => 'sun', 'type' => 'core' }
      )
    end

    before do
      stub(registry).known { ['rec.one', 'sun.one', 'otter ⑂ feat'] }
    end

    {
      %w[forks fe*] => { forks: true, fork_globs: ['fe*'] },
      %w[fe* forks] => { forks: true, fork_globs: ['fe*'] },
      %w[fork fe*] => { forks: true, groups: ['fe*'] },
      %w[forks ott*] => { forks: true, fork_globs: ['ott*'] },
      %w[forks -fe*] => {
        forks: true,
        minus: [{ type: nil, forks: false, sets: [], fork_globs: ['fe*'] }]
      },
      %w[-forks fe*] => {
        forks: false, globs: ['fe*'],
        minus: [{ type: nil, forks: true, sets: [] }]
      },
      %w[ls fe*] => { forks: false, globs: ['fe*'] }
    }.each do |text, args|
      context "when the words are #{text.join(' ')}" do
        let(:words) { text }

        before do
          mock(dude_list).call(nil, **args) { 'otter ⑂ feat' }
        end

        it 'prints the rows the words keep' do
          expect { sut.call }.to output("otter ⑂ feat\n").to_stdout
        end
      end
    end
  end

  describe '#call' do
    context 'when the type comes before the dom' do
      let(:words) { %w[forks dom rec] }
      let(:listing) { "🎳 rec\n  rec ⑂ new" }

      before do
        mock(dude_list).call(nil, forks: true, dom: 'rec') { listing }
      end

      it 'prints the dom and type rows when the type comes first' do
        expect { sut.call }.to output("🎳 rec\n  rec ⑂ new\n").to_stdout
      end
    end

    context 'when the dom comes before the type' do
      let(:listing) { "🎳 rec\n  rec ⑂ new" }

      before do
        mock(dude_list).call(nil, forks: true, dom: 'rec') { listing }
      end

      it 'prints the dom and type rows when the dom comes first' do
        expect { sut.call }.to output("🎳 rec\n  rec ⑂ new\n").to_stdout
      end
    end

    context 'when a known idol has no forks' do
      let(:words) { %w[forks idol oak] }
      let(:exact) { Object.new }
      let(:listing) { '' }

      before do
        stub(Dude::Dudes::Lists::Exact).new { exact }
        stub(exact).verify!('idol', 'oak')
      end

      it 'prints 0 dudes' do
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end
    end

    context 'when an idol name in the chain is unknown' do
      let(:words) { %w[forks idol gecko] }
      let(:exact) { Object.new }
      let(:text) { 'no idol named gecko' }

      before do
        stub(Dude::Dudes::Lists::Exact).new { exact }
        stub(exact).verify!('idol', 'gecko') { raise Dude::Refusal, text }
      end

      it 'exits 1 naming the idol' do
        expect { sut.call }.to raise_error(Dude::Refusal, text)
      end
    end

    context 'when the fork is in the roster but not live' do
      let(:words) { %w[fork rec.one] }

      before do
        mock(dude_list).call(nil, forks: true, groups: ['rec.one']) do
          'rec ⑂ one'
        end
      end

      it 'prints the gone fork struck' do
        expect { sut.call }.to output("rec ⑂ one\n").to_stdout
      end
    end

    context 'when the fork is live but not in the roster' do
      let(:words) { %w[fork moss] }

      before do
        stub(agents).rows('--all') { [{ 'name' => 'elm ⑂ moss' }] }
      end

      it 'aborts, a live name with the mark and no roster row is no fork' do
        must_refuse("no fork named moss\n") { sut.call }
      end
    end

    context 'when the fork is neither live nor in the roster' do
      let(:words) { %w[fork oak] }

      it 'exits 1 naming the fork' do
        must_refuse("no fork named oak\n") { sut.call }
      end
    end

    context 'when a gone fork is taken out by minus' do
      let(:words) { %w[forks -fork rec.one] }

      before do
        minus = [{ type: nil, forks: true, sets: [], groups: ['rec.one'] }]
        mock(dude_list).call(nil, forks: true, minus: minus) { 'oak ⑂ thorn' }
      end

      it 'prints the forks the minus does not take out' do
        expect { sut.call }.to output("oak ⑂ thorn\n").to_stdout
      end
    end

    context 'when a gone fork is named by dude' do
      let(:words) { %w[@ rec.one] }

      before do
        mock(renderer).new(anything, store, registry, struck: true) do
          dude_list
        end
        mock(dude_list).call(nil, forks: false, dudes: ['rec.one']) do
          'rec ⑂ one'
        end
      end

      it 'renders the set struck when a dude is named' do
        expect { sut.call }.to output("rec ⑂ one\n").to_stdout
      end
    end

    context 'when a glob matches no row' do
      let(:words) { %w[ls *zzz] }

      it 'prints 0 dudes' do
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end
    end

    context 'when a dude is named exactly' do
      let(:words) { %w[@ nag] }
      let(:listing) { 'silo ⑂ nag' }

      it 'prints the rows without a count' do
        expect { sut.call }.to output("silo ⑂ nag\n").to_stdout
      end
    end

    context 'when a glob is given after the plural' do
      let(:words) { %w[ls kent*] }

      before do
        mock(dude_list).call(nil, forks: false, globs: ['kent*']) do
          'dude.kent'
        end
      end

      it 'prints only the rows the glob matches' do
        expect { sut.call }.to output("dude.kent\n").to_stdout
      end
    end

    context 'when a type, a dom and a glob are given' do
      let(:words) { %w[dom rec forks *kent] }

      before do
        mock(dude_list).call(
          nil, forks: true, dom: 'rec', fork_globs: ['*kent']
        ) do
          'rec ⑂ kent'
        end
      end

      it 'prints the fork rows of the dom that match' do
        expect { sut.call }.to output("rec ⑂ kent\n").to_stdout
      end
    end

    context 'when a type and a dude are given' do
      let(:words) { %w[forks @ nag] }

      before do
        mock(dude_list).call(nil, forks: true, dudes: ['nag']) { 'silo ⑂ nag' }
      end

      it 'prints the fork rows with the dude' do
        expect { sut.call }.to output("silo ⑂ nag\n").to_stdout
      end
    end

    context 'when the forks command is given' do
      let(:words) { %w[forks] }

      before do
        mock(renderer).new(anything, store, registry, struck: true) do
          dude_list
        end
        mock(dude_list).call(nil, forks: true) { 'oak ⑂ thorn' }
      end

      it 'prints the gone forks struck' do
        expect { sut.call }.to output("oak ⑂ thorn\n").to_stdout
      end
    end

    context 'when the dom forks command is given' do
      let(:words) { %w[dom oak forks] }

      before do
        dont_allow(renderer)
          .new(anything, store, registry, struck: false)
        mock(renderer).new(anything, store, registry, struck: true) do
          dude_list
        end
        mock(dude_list).call(nil, forks: true, dom: 'oak') { 'oak ⑂ thorn' }
      end

      it 'prints the gone forks of the dom struck' do
        expect { sut.call }.to output("oak ⑂ thorn\n").to_stdout
      end
    end

    context 'when the forks of a solo are given' do
      let(:words) { %w[solo sun.one forks] }
      let(:roster_rows) do
        super().merge('sun.one' => { 'type' => 'solo' })
      end

      before do
        dont_allow(renderer)
          .new(anything, store, registry, struck: false)
        mock(renderer).new(anything, store, registry, struck: true) do
          dude_list
        end
        mock(dude_list).call('solo', forks: true, named: 'sun.one') do
          'oak ⑂ thorn'
        end
      end

      it 'prints the gone forks of the solo struck' do
        expect { sut.call }.to output("oak ⑂ thorn\n").to_stdout
      end
    end

    context 'when the dom and type match no row' do
      let(:listing) { '' }

      it 'prints nothing when the dom and type match no row' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when the forks are listed and no row is left' do
      let(:words) { %w[forks] }
      let(:listing) { '' }

      it 'prints an empty line when no row matches and no dom is given' do
        expect { sut.call }.to output("\n").to_stdout
      end
    end

    context 'when the dom and a dude match no row' do
      let(:words) { %w[dom rec @ nag] }
      let(:listing) { '' }

      it 'prints nothing when the dom and a dude match no row' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when two different doms are given' do
      let(:words) { %w[dom rec dom sun] }

      it 'prints nothing when two different doms are given' do
        expect { sut.call }.to output('').to_stdout
      end

      context 'when the list has rows anyway' do
        let(:listing) { 'rec.one' }

        it 'still prints nothing for two different doms' do
          expect { sut.call }.to output('').to_stdout
        end
      end
    end

    context 'when two different doms and a dude are given' do
      let(:words) { %w[dom rec dom sun @ nag] }

      it 'prints nothing when two different doms and a dude are given' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when the dom is unknown' do
      let(:words) { %w[dom nope] }

      it 'exits 1 naming the dom' do
        expect { sut.call }.to raise_error(Dude::Refusal, 'unknown dom: nope')
      end
    end

    context 'when a type comes before an unknown dom' do
      let(:words) { %w[forks dom nope] }

      it 'exits 1 naming the dom' do
        expect { sut.call }.to raise_error(Dude::Refusal, 'unknown dom: nope')
      end
    end

    context 'when the dude is a removed dude that is live' do
      let(:words) { %w[@ otter] }

      before do
        stub(registry).removed { ['otter'] }
        stub(registry).removed_rows { { 'otter' => { 'id' => 'o' } } }
        stub(agents).rows('--all') do
          [{ 'name' => 'otter', 'sessionId' => 'x', 'state' => 'idle' }]
        end
        stub(dude_list).blocks { [['plum', [['otter', 'x']]]] }
      end

      it 'keeps the live dude as a name' do
        expect(sut.all_names).to eq(['otter'])
      end
    end

    context 'when no dude is named' do
      let(:words) { %w[forks] }
      let(:listing) { 'oak ⑂ thorn' }

      before { dont_allow(Dude::Dudes::Lists::Known).new }

      it 'does not read the known names' do
        expect { sut.call }.to output("oak ⑂ thorn\n").to_stdout
      end
    end

    context 'when a removed dude that no row shows is named' do
      let(:words) { %w[@ otter] }

      before do
        stub(registry).known { ['otter'] }
        stub(registry).removed { ['otter'] }
      end

      it 'takes the hidden removed dude as a known name' do
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end
    end

    context 'when a removed dude with no live row is in the list' do
      let(:words) { %w[forks] }

      before do
        stub(registry).removed { ['otter'] }
        stub(dude_list).blocks { [['plum', [['otter', 'x']]]] }
      end

      it 'leaves the hidden removed dude out of all names' do
        expect(sut.all_names).to eq([])
      end
    end

    context 'when a minus solo is known only to the registry rows' do
      let(:words) { %w[dom rec -solo heron] }

      before do
        stub(registry).known_rows { { 'heron' => { 'type' => 'solo' } } }
        dont_allow(Dude::Dudes::Lists::Exact).refuse
      end

      it 'takes the solo as a known name' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when the registry knows a dude that is not in its roster' do
      let(:words) { %w[@ otter] }

      before do
        stub(registry).known { ['otter'] }
        dont_allow(Dude::Dudes::Lists::Exact).refuse
      end

      it 'takes the dude as a known name' do
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end
    end

    context 'when the registry has no dude but the parked store does' do
      let(:words) { %w[@ otter] }

      before do
        stub(parked).read { { 'otter' => { 'id' => 'a1', 'cwd' => '/x' } } }
        dont_allow(Dude::Dudes::Lists::Exact).refuse
      end

      it 'takes the dude as a known name' do
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end

      context 'when the list has no row for the parked dude' do
        before { stub(dude_list).blocks { [] } }

        it 'gives the parked dude as a name of the set' do
          expect(sut.all_names).to eq(['otter'])
        end
      end

      context 'when another dude is named' do
        let(:words) { %w[@ rec.one] }

        before { stub(dude_list).blocks { [] } }

        it 'does not give the parked dude nobody named' do
          expect(sut.all_names).to eq([])
        end
      end

      context 'when the parked dude is removed' do
        before do
          stub(registry).removed { ['otter'] }
          stub(registry).removed_rows { { 'otter' => { 'id' => 'o' } } }
        end

        context 'when the list has no row for it' do
          before { stub(dude_list).blocks { [] } }

          it 'names it as no dude, as for a name not known' do
            must_refuse("no dude named otter\n") { sut.all_names }
          end
        end

        context 'when the list has its row' do
          before { stub(dude_list).blocks { [['plum', [['otter', 'x']]]] } }

          it 'refuses the removed dude even when the list has its row' do
            must_refuse("no dude named otter\n") { sut.all_names }
          end
        end
      end
    end

    context 'when the dude is unknown' do
      let(:words) { %w[@ nope] }

      it 'exits 1 naming the dude' do
        must_refuse("no dude named nope\n") { sut.call }
      end
    end

    context 'when the dom and the dude are both unknown' do
      let(:words) { %w[@ nope dom nope] }

      it 'checks the dom before the dude' do
        expect { sut.call }.to raise_error(SystemExit, 'unknown dom: nope')
      end
    end

    context 'when dude_names is asked for' do
      let(:words) { %w[dom fig] }
      let(:blocks) { [['🎳 rec', [['rec.one', 'a'], ['gull', 'b']]]] }

      before do
        stub(dude_list).blocks { blocks }
      end

      it 'gives the names of the set that are in the roster' do
        expect(sut.dude_names).to eq(['rec.one'])
      end

      context 'when the names are asked with the list without struck rows' do
        before do
          mock(renderer)
            .new(anything, anything, registry, struck: false) { dude_list }
        end

        it 'gives the names the list shows' do
          expect(sut.all_names).to eq(['rec.one', 'gull'])
        end
      end

      context 'when every row is asked for' do
        before do
          mock(renderer)
            .new(anything, anything, registry, struck: true) { dude_list }
        end

        it 'gives every row of the set when asked for every' do
          expect(sut.dude_names(every: true)).to eq(['rec.one'])
        end
      end
    end

    context 'when the gone rows are asked for' do
      let(:blocks) { [['🎳 rec', [['rec.one', 'a']]]] }

      before { stub(dude_list).blocks { blocks } }

      context 'when the set is forks' do
        let(:words) { %w[forks] }

        before do
          mock(renderer)
            .new(anything, anything, registry, struck: true) { dude_list }
        end

        it 'gives the gone forks too' do
          expect(sut.all_names).to eq(['rec.one'])
        end
      end

      context 'when a dude is named' do
        let(:words) { %w[@ rec.one] }

        before do
          mock(renderer)
            .new(anything, anything, registry, struck: true) { dude_list }
        end

        it 'gives the gone row of the dude too' do
          expect(sut.all_names).to eq(['rec.one'])
        end
      end
    end

    %w[on off wake sort].each do |verb|
      context "when the dom is #{verb}" do
        let(:words) { ['dom', verb] }
        let(:text) { "unknown dom: #{verb}" }

        before { stub(store).verify!(verb) { raise Dude::Refusal, text } }

        it 'reads the word as a dom name and exits 1' do
          expect { sut.call }.to raise_error(Dude::Refusal, text)
        end
      end
    end

    context 'when a dom and nags are given' do
      let(:words) { %w[dom rec nags] }

      before do
        mock(dude_list)
          .call(nil, forks: false, dom: 'rec', sets: [['rec.one']]) do
          'rec ⑂ one'
        end
      end

      it 'prints the waiting rows of the dom' do
        expect { sut.call }.to output("rec ⑂ one\n").to_stdout
      end
    end

    context 'when dudes and loops are given' do
      let(:words) { %w[ls loops] }

      before do
        mock(dude_list).call(nil, forks: false, sets: [['gamma']]) { 'gamma' }
      end

      it 'prints the loop rows' do
        expect { sut.call }.to output("gamma\n").to_stdout
      end
    end

    context 'when a don follows nags' do
      let(:words) { %w[nags don rec] }
      let(:don_name) { Object.new }

      before do
        stub(Dude::Dom::DonName).new { don_name }
        stub(don_name).call { 'rec.one' }
        mock(dude_list)
          .call(nil, forks: false, sets: [['rec.one'], ['rec.one']]) do
          'rec.one'
        end
      end

      it 'prints the rows of the don that has a nag' do
        expect { sut.call }.to output("rec.one\n").to_stdout
      end
    end

    context 'when a don is given with no filter' do
      let(:words) { %w[ls don rec] }
      let(:don_name) { Object.new }

      before do
        stub(Dude::Dom::DonName).new { don_name }
        stub(don_name).call { 'rec.one' }
        mock(dude_list).call(nil, forks: false, sets: [['rec.one']]) do
          'rec.one'
        end
      end

      it 'prints the rows of the don' do
        expect { sut.call }.to output("rec.one\n").to_stdout
      end
    end

    context 'when the don dom is unknown' do
      let(:words) { %w[nags don nope] }

      it 'exits 1 naming the dom' do
        expect { sut.call }.to raise_error(Dude::Refusal, 'unknown dom: nope')
      end
    end

    context 'when a set without forks is listed' do
      let(:words) { %w[dom fig] }

      before do
        mock(renderer)
          .new(anything, anything, registry, struck: false) { dude_list }
      end

      it 'lists the dudes without struck rows' do
        sut.call
      end
    end

    context 'when no renderer is given' do
      let(:words) { %w[dom fig] }

      before do
        mock(Dude::Dudes::Lists::List)
          .new(anything, anything, registry, struck: false) { dude_list }
      end

      it 'lists the dudes with the plain list' do
        described_class.new(words, registry).call
      end
    end
  end

  describe 'with minus filters' do
    context 'when a minus type is given' do
      let(:words) { %w[ls -solos] }

      before do
        minus = [{ type: 'solo', forks: false, sets: [] }]
        mock(dude_list).call(nil, forks: false, minus: minus) do
          'elm.wren'
        end
      end

      it 'prints the rows the type does not keep' do
        expect { sut.call }.to output("elm.wren\n").to_stdout
      end
    end

    context 'when the minus filters take out every row' do
      let(:words) { %w[solos -solos] }

      it 'prints 0 dudes' do
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end
    end

    context 'when a minus dom is unknown' do
      let(:words) { %w[ls -dom nope] }

      it 'exits 1 naming the dom' do
        expect { sut.call }.to raise_error(Dude::Refusal, 'unknown dom: nope')
      end
    end
  end

  describe 'default sources' do
    let(:args) { [words, registry] }

    before do
      stub(Dude::Loops::NagList).new { nags }
      stub(Dude::Loops::List).new { loops }
    end

    context 'when the loops filter is given' do
      let(:words) { %w[ls loops] }

      before do
        mock(dude_list).call(nil, forks: false, sets: [['gamma']]) { 'gamma' }
      end

      it 'prints the loops rows' do
        expect { sut.call }.to output("gamma\n").to_stdout
      end
    end

    context 'when the nags filter is given' do
      let(:words) { %w[ls nags] }

      before do
        mock(dude_list)
          .call(nil, forks: false, sets: [['rec.one']]) { 'rec.one' }
      end

      it 'prints the nags rows' do
        expect { sut.call }.to output("rec.one\n").to_stdout
      end
    end

    context 'when the color filter is given' do
      let(:words) { %w[ls color] }
      let(:colored) { Object.new }

      before do
        stub(Dude::Dudes::Lists::Colored).new { colored }
        stub(colored).names { ['tan'] }
        mock(dude_list).call(nil, forks: false, sets: [['tan']]) { 'tan' }
      end

      it 'prints the colored rows' do
        expect { sut.call }.to output("tan\n").to_stdout
      end
    end
  end

  describe '#blocks' do
    let(:blocks) { [['🎳 rec', [['rec.one', '  rec.one']]]] }

    before { stub(dude_list).blocks { blocks } }

    it 'gives the blocks of the set' do
      expect(sut.blocks).to eq(blocks)
    end

    context 'when the forks are asked with no struck option' do
      let(:words) { %w[forks] }

      before do
        dont_allow(renderer)
          .new(anything, store, registry, struck: false)
        mock(renderer)
          .new(anything, store, registry, struck: true) { dude_list }
      end

      it 'lists the forks with no session too' do
        sut.blocks
      end
    end

    context 'when the filters contradict each other' do
      let(:words) { %w[dom rec dom sun eli] }

      it 'gives no blocks' do
        expect(sut.blocks).to eq([])
      end
    end

    context 'when the dom is unknown' do
      let(:words) { %w[dom nope eli] }

      it 'exits 1 naming the dom' do
        expect { sut.blocks }.to raise_error(Dude::Refusal, 'unknown dom: nope')
      end
    end
  end

  describe '#blocks with the forks' do
    let(:words) { %w[forks] }

    before { mock(dude_list).blocks(nil, forks: true) { [] } }

    it 'asks the blocks for the forks' do
      sut.blocks
    end
  end
end
