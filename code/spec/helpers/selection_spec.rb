require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/selection'
require_relative '../../lib/dude/nags/list'
require_relative '../../lib/dude/loops/list'
require_relative '../../lib/dude/silo/colored'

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
  let(:silo_list) { Object.new }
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
    stub(registry).doms { { 'sun' => {} } }
    stub(registry).removed { [] }
    stub(registry).known { ['rec.one', 'sun.one'] }
    stub(registry).known_rows { roster_rows }
    stub(store).verify!
    stub(store).verify!('nope') { abort 'unknown dom: nope' }
    stub(Dude::Dom::Store).new { store }
    stub(Dude::Loops::Agents).new { agents }
    stub(agents).rows('--all') { [{ 'name' => 'nag' }] }
    stub(Dude::Silo::Parked).new { parked }
    stub(parked).read { {} }
    stub(renderer).new { silo_list }
    stub(silo_list).call { listing }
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
          mock(silo_list).call(nil, **args) { 'otter ⑂ feat' }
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

      it 'prints the dom and type rows' do
        expect { sut.call }.to output("🎳 rec\n  rec ⑂ new\n").to_stdout
      end
    end

    context 'when the dom comes before the type' do
      let(:listing) { "🎳 rec\n  rec ⑂ new" }

      it 'prints the dom and type rows' do
        expect { sut.call }.to output("🎳 rec\n  rec ⑂ new\n").to_stdout
      end
    end

    context 'when a known idol has no forks' do
      let(:words) { %w[forks idol oak] }
      let(:exact) { Object.new }
      let(:listing) { '' }

      before do
        stub(Dude::Silo::Exact).new { exact }
        stub(exact).verify!('idol', 'oak')
      end

      it 'prints 0 dudes' do
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end
    end

    context 'when an idol name in the chain is unknown' do
      let(:words) { %w[forks idol gecko] }
      let(:exact) { Object.new }

      before do
        stub(Dude::Silo::Exact).new { exact }
        stub(exact).verify!('idol', 'gecko') { abort 'no idol named gecko' }
      end

      it 'exits 1 naming the idol' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("no idol named gecko\n").to_stderr
      end
    end

    context 'when the fork is in the roster but not live' do
      let(:words) { %w[fork rec.one] }

      before do
        mock(silo_list).call(nil, forks: true, groups: ['rec.one']) do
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
        expect { sut.call }
          .to raise_error(SystemExit, 'no fork named moss')
      end
    end

    context 'when the fork is neither live nor in the roster' do
      let(:words) { %w[fork oak] }

      it 'exits 1 naming the fork' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("no fork named oak\n").to_stderr
      end
    end

    context 'when a gone fork is taken out by minus' do
      let(:words) { %w[forks -fork rec.one] }

      before do
        minus = [{ type: nil, forks: true, sets: [], groups: ['rec.one'] }]
        mock(silo_list).call(nil, forks: true, minus: minus) { 'oak ⑂ thorn' }
      end

      it 'prints the forks the minus does not take out' do
        expect { sut.call }.to output("oak ⑂ thorn\n").to_stdout
      end
    end

    context 'when a gone fork is named by silo' do
      let(:words) { %w[silo rec.one] }

      before do
        mock(renderer).new(anything, store, registry, struck: true) do
          silo_list
        end
        mock(silo_list).call(nil, forks: false, silos: ['rec.one']) do
          'rec ⑂ one'
        end
      end

      it 'renders the set struck when a silo is named' do
        expect { sut.call }.to output("rec ⑂ one\n").to_stdout
      end
    end

    context 'when a glob matches no row' do
      let(:words) { %w[ls *zzz] }

      it 'prints 0 dudes' do
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end
    end

    context 'when a silo is named exactly' do
      let(:words) { %w[silo nag] }
      let(:listing) { 'silo ⑂ nag' }

      it 'prints the rows without a count' do
        expect { sut.call }.to output("silo ⑂ nag\n").to_stdout
      end
    end

    context 'when a glob is given after the plural' do
      let(:words) { %w[ls kent*] }

      before do
        mock(silo_list).call(nil, forks: false, globs: ['kent*']) do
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
        mock(silo_list).call(
          nil, forks: true, dom: 'rec', fork_globs: ['*kent']
        ) do
          'rec ⑂ kent'
        end
      end

      it 'prints the fork rows of the dom that match' do
        expect { sut.call }.to output("rec ⑂ kent\n").to_stdout
      end
    end

    context 'when a type and a silo are given' do
      let(:words) { %w[forks silo nag] }

      before do
        mock(silo_list).call(nil, forks: true, silos: ['nag']) { 'silo ⑂ nag' }
      end

      it 'prints the fork rows with the silo' do
        expect { sut.call }.to output("silo ⑂ nag\n").to_stdout
      end
    end

    context 'when the forks command is given' do
      let(:words) { %w[forks] }

      before do
        mock(renderer).new(anything, store, registry, struck: true) do
          silo_list
        end
        mock(silo_list).call(nil, forks: true) { 'oak ⑂ thorn' }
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
          silo_list
        end
        mock(silo_list).call(nil, forks: true, dom: 'oak') { 'oak ⑂ thorn' }
      end

      it 'prints the gone forks of the dom struck' do
        expect { sut.call }.to output("oak ⑂ thorn\n").to_stdout
      end
    end

    context 'when the forks of a core are given' do
      let(:words) { %w[core sun.one forks] }

      before do
        dont_allow(renderer)
          .new(anything, store, registry, struck: false)
        mock(renderer).new(anything, store, registry, struck: true) do
          silo_list
        end
        mock(silo_list).call('core', forks: true, named: 'sun.one') do
          'oak ⑂ thorn'
        end
      end

      it 'prints the gone forks of the core struck' do
        expect { sut.call }.to output("oak ⑂ thorn\n").to_stdout
      end
    end

    context 'when the dom and type match no row' do
      let(:listing) { '' }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when the dom and a silo match no row' do
      let(:words) { %w[dom rec silo nag] }
      let(:listing) { '' }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when two different doms are given' do
      let(:words) { %w[dom rec dom sun] }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when two different doms and a silo are given' do
      let(:words) { %w[dom rec dom sun silo nag] }

      it 'prints nothing' do
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when the dom is unknown' do
      let(:words) { %w[dom nope] }

      it 'exits 1 naming the dom' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("unknown dom: nope\n").to_stderr
      end
    end

    context 'when a type comes before an unknown dom' do
      let(:words) { %w[forks dom nope] }

      it 'exits 1 naming the dom' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("unknown dom: nope\n").to_stderr
      end
    end

    context 'when the silo is a removed silo that is live' do
      let(:words) { %w[silo otter] }

      before do
        stub(registry).removed { ['otter'] }
        stub(registry).removed_rows { { 'otter' => { 'id' => 'o' } } }
        stub(agents).rows('--all') do
          [{ 'name' => 'otter', 'sessionId' => 'x', 'state' => 'idle' }]
        end
      end

      it 'keeps the live silo as a name' do
        stub(silo_list).blocks { [['plum', [['otter', 'x']]]] }
        expect(sut.all_names).to eq(['otter'])
      end
    end

    context 'when a minus solo is known only to the registry rows' do
      let(:words) { %w[dom rec -solo heron] }

      before do
        stub(registry).known_rows { { 'heron' => { 'type' => 'solo' } } }
      end

      it 'takes the solo as a known name' do
        dont_allow(Dude::Silo::Exact).abort_missing
        expect { sut.call }.to output('').to_stdout
      end
    end

    context 'when the registry knows a silo that is not in its roster' do
      let(:words) { %w[silo otter] }

      before { stub(registry).known { ['otter'] } }

      it 'takes the silo as a known name' do
        dont_allow(Dude::Silo::Exact).abort_missing
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end
    end

    context 'when the registry has no silo but the parked store does' do
      let(:words) { %w[silo otter] }

      before do
        stub(parked).read { { 'otter' => { 'id' => 'a1', 'cwd' => '/x' } } }
      end

      it 'takes the silo as a known name' do
        dont_allow(Dude::Silo::Exact).abort_missing
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end

      it 'gives the parked silo as a name of the set' do
        stub(silo_list).blocks { [] }
        expect(sut.all_names).to eq(['otter'])
      end

      context 'when the parked silo is removed' do
        before do
          stub(registry).removed { ['otter'] }
          stub(registry).removed_rows { { 'otter' => { 'id' => 'o' } } }
        end

        it 'names it as no dude, as for a name not known' do
          stub(silo_list).blocks { [] }
          expect { sut.all_names }
            .to output("no dude named otter\n").to_stderr
            .and raise_error(SystemExit)
        end

        it 'leaves the removed silo out of all names' do
          stub(silo_list).blocks { [['plum', [['otter', 'x']]]] }
          expect { sut.all_names }.to raise_error(SystemExit)
        end
      end
    end

    context 'when the silo is unknown' do
      let(:words) { %w[silo nope] }

      it 'exits 1 naming the silo' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("no dude named nope\n").to_stderr
      end
    end

    context 'when silo_names is asked for' do
      let(:words) { %w[dom fig] }
      let(:silo_list) { Object.new }
      let(:blocks) { [['🎳 rec', [['rec.one', 'a'], ['gull', 'b']]]] }

      before do
        stub(silo_list).blocks { blocks }
      end

      it 'gives the names of the set that are in the roster' do
        expect(sut.silo_names).to eq(['rec.one'])
      end

      it 'gives the names the list shows' do
        mock(renderer)
          .new(anything, anything, registry, struck: false) { silo_list }
        expect(sut.all_names).to eq(['rec.one', 'gull'])
      end

      it 'gives every row of the set when asked for every' do
        mock(renderer)
          .new(anything, anything, registry, struck: true) { silo_list }
        expect(sut.silo_names(every: true)).to eq(['rec.one'])
      end
    end

    context 'when the gone rows are asked for' do
      let(:blocks) { [['🎳 rec', [['rec.one', 'a']]]] }

      before { stub(silo_list).blocks { blocks } }

      context 'when the set is forks' do
        let(:words) { %w[forks] }

        it 'gives the gone forks too' do
          mock(renderer)
            .new(anything, anything, registry, struck: true) { silo_list }
          expect(sut.all_names).to eq(['rec.one'])
        end
      end

      context 'when a silo is named' do
        let(:words) { %w[silo rec.one] }

        it 'gives the gone row of the silo too' do
          mock(renderer)
            .new(anything, anything, registry, struck: true) { silo_list }
          expect(sut.all_names).to eq(['rec.one'])
        end
      end
    end

    %w[on off wake sort].each do |verb|
      context "when the dom is #{verb}" do
        let(:words) { ['dom', verb] }

        before { stub(store).verify!(verb) { abort "unknown dom: #{verb}" } }

        it 'reads the word as a dom name and exits 1' do
          expect do
            expect { sut.call }.to raise_error(SystemExit) do |error|
              expect(error.status).to eq(1)
            end
          end.to output("unknown dom: #{verb}\n").to_stderr
        end
      end
    end

    context 'when a dom and nags are given' do
      let(:words) { %w[dom rec nags] }

      before do
        mock(silo_list)
          .call(nil, forks: false, dom: 'rec', sets: [['rec.one']]) do
          'rec ⑂ one'
        end
      end

      it 'prints the waiting rows of the dom' do
        expect { sut.call }.to output("rec ⑂ one\n").to_stdout
      end
    end

    context 'when silos and loops are given' do
      let(:words) { %w[ls loops] }

      before do
        mock(silo_list).call(nil, forks: false, sets: [['gamma']]) { 'gamma' }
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
        mock(silo_list)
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
        mock(silo_list).call(nil, forks: false, sets: [['rec.one']]) do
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
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("unknown dom: nope\n").to_stderr
      end
    end

    context 'when a set without forks is listed' do
      let(:words) { %w[dom fig] }

      before do
        mock(renderer)
          .new(anything, anything, registry, struck: false) { silo_list }
      end

      it 'lists the silos without struck rows' do
        sut.call
      end
    end

    context 'when no renderer is given' do
      let(:words) { %w[dom fig] }

      before do
        mock(Dude::Silo::List)
          .new(anything, anything, registry, struck: false) { silo_list }
      end

      it 'lists the silos with the plain list' do
        described_class.new(words, registry).call
      end
    end
  end

  describe 'with minus filters' do
    context 'when a minus type is given' do
      let(:words) { %w[ls -cores] }

      before do
        minus = [{ type: 'core', forks: false, sets: [] }]
        mock(silo_list).call(nil, forks: false, minus: minus) do
          'elm.wren'
        end
      end

      it 'prints the rows the type does not keep' do
        expect { sut.call }.to output("elm.wren\n").to_stdout
      end
    end

    context 'when the minus filters take out every row' do
      let(:words) { %w[cores -cores] }

      it 'prints 0 dudes' do
        expect { sut.call }.to output("0 dudes\n").to_stdout
      end
    end

    context 'when a minus dom is unknown' do
      let(:words) { %w[ls -dom nope] }

      it 'exits 1 naming the dom' do
        expect do
          expect { sut.call }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("unknown dom: nope\n").to_stderr
      end
    end
  end

  describe 'when no sources are given' do
    let(:args) { [%w[ls nags], registry] }

    before do
      stub(Dude::Nags::List).new { nags }
      stub(Dude::Loops::List).new { loops }
      mock(silo_list).call(nil, forks: false, sets: [['rec.one']]) { 'rec.one' }
    end

    it 'reads the nags double for the nags filter' do
      expect { sut.call }.to output("rec.one\n").to_stdout
    end
  end

  describe 'default sources' do
    let(:sources) { Dude::Filters.sources }

    before do
      stub(Dude::Nags::List).new { nags }
      stub(Dude::Loops::List).new { loops }
    end

    context 'when the loops filter is given' do
      let(:words) { %w[ls loops] }

      before do
        mock(silo_list).call(nil, forks: false, sets: [['gamma']]) { 'gamma' }
      end

      it 'prints the loops rows' do
        expect { sut.call }.to output("gamma\n").to_stdout
      end
    end

    context 'when the nags filter is given' do
      let(:words) { %w[ls nags] }

      before do
        mock(silo_list)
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
        stub(Dude::Silo::Colored).new { colored }
        stub(colored).names { ['tan'] }
        mock(silo_list).call(nil, forks: false, sets: [['tan']]) { 'tan' }
      end

      it 'prints the colored rows' do
        expect { sut.call }.to output("tan\n").to_stdout
      end
    end
  end

  describe '#blocks' do
    let(:blocks) { [['🎳 rec', [['rec.one', '  rec.one']]]] }

    before { stub(silo_list).blocks { blocks } }

    it 'gives the blocks of the set' do
      expect(sut.blocks).to eq(blocks)
    end

    context 'when the forks are asked with no struck option' do
      let(:words) { %w[forks] }

      before do
        dont_allow(renderer)
          .new(anything, store, registry, struck: false)
        mock(renderer)
          .new(anything, store, registry, struck: true) { silo_list }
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
        expect do
          expect { sut.blocks }.to raise_error(SystemExit) do |error|
            expect(error.status).to eq(1)
          end
        end.to output("unknown dom: nope\n").to_stderr
      end
    end
  end
end
