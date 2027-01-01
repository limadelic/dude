require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/selection'
require_relative '../../../../lib/dude/dudes/talk/loops/nag_list'
require_relative '../../../../lib/dude/dudes/talk/loops/list'
require_relative '../../../../lib/dude/dudes/lists/colored'

module Dude
  module Interface
    module Target
      describe Selection do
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
        let(:waiting) do
          [['rec.one', '1h', 'waits', '/fixture/a/state.json', true]]
        end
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
          stub(registry).all_doms { {} }
          stub(registry).known { ['rec.one', 'sun.one'] }
          stub(registry).known_rows { roster_rows }
          stub(registry).removed_rows { {} }
          stub(registry).trashed_rows { {} }
          stub(registry).trashed { [] }
          stub(store).verify!
          stub(store).verify!('nope') { raise Refusal, 'unknown dom: nope' }
          stub(Dudes::Dom::Store).new { store }
          stub(Claude::Agents).new { agents }
          stub(agents).rows('--all') { [{ 'name' => 'nag' }] }
          stub(Dudes::Sleep::Parked).new { parked }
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
              minus: [
                { type: nil, forks: false, sets: [], fork_globs: ['fe*'] }
              ]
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
                mock(Terminal).puts('otter ⑂ feat')
              end

              it('prints the rows the words keep') { sut.call }
            end
          end
        end

        describe '#call' do
          context 'when the type comes before the dom' do
            let(:words) { %w[forks dom rec] }
            let(:listing) { "🎳 rec\n  rec ⑂ new" }

            before do
              mock(dude_list).call(nil, forks: true, dom: 'rec') { listing }
              mock(Terminal).puts("🎳 rec\n  rec ⑂ new")
            end

            it('prints the dom and type rows when the type comes first') do
              sut.call
            end
          end

          context 'when the dom comes before the type' do
            let(:listing) { "🎳 rec\n  rec ⑂ new" }

            before do
              mock(dude_list).call(nil, forks: true, dom: 'rec') { listing }
              mock(Terminal).puts("🎳 rec\n  rec ⑂ new")
            end

            it('prints the dom and type rows when the dom comes first') do
              sut.call
            end
          end

          context 'when a known idol has no forks' do
            let(:words) { %w[forks idol oak] }
            let(:exact) { Object.new }
            let(:listing) { '' }

            before do
              stub(Exact).new { exact }
              stub(exact).verify!('idol', 'oak')
              mock(Terminal).puts('0 dudes')
            end

            it('prints 0 dudes') { sut.call }
          end

          context 'when an idol name in the chain is unknown' do
            let(:words) { %w[forks idol gecko] }
            let(:exact) { Object.new }
            let(:text) { 'no idol named gecko' }

            before do
              stub(Exact).new { exact }
              stub(exact).verify!('idol', 'gecko') { raise Refusal, text }
            end

            it 'exits 1 naming the idol' do
              expect { sut.call }.to raise_error(Refusal, text)
            end
          end

          context 'when the fork is in the roster but not live' do
            let(:words) { %w[fork rec.one] }

            before do
              mock(dude_list).call(nil, forks: true, groups: ['rec.one']) do
                'rec ⑂ one'
              end
              mock(Terminal).puts('rec ⑂ one')
            end

            it('prints the gone fork struck') { sut.call }
          end

          context 'when the fork is live but not in the roster' do
            let(:words) { %w[fork moss] }

            before do
              stub(agents).rows('--all') { [{ 'name' => 'elm ⑂ moss' }] }
            end

            it 'aborts when a live name has the mark and no roster row' do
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
              minus = [
                { type: nil, forks: true, sets: [], groups: ['rec.one'] }
              ]
              mock(dude_list).call(nil, forks: true, minus: minus) do
                'oak ⑂ thorn'
              end
              mock(Terminal).puts('oak ⑂ thorn')
            end

            it('prints the forks the minus does not take out') { sut.call }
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
              mock(Terminal).puts('rec ⑂ one')
            end

            it('renders the set struck when a dude is named') { sut.call }
          end

          context 'when a glob matches no row' do
            let(:words) { %w[ls *zzz] }

            before { mock(Terminal).puts('0 dudes') }

            it('prints 0 dudes') { sut.call }
          end

          context 'when there are no dudes at all' do
            let(:words) { %w[ls] }
            let(:roster_rows) { {} }
            let(:yes) { Object.new }

            before do
              stub(registry).known { [] }
              stub(agents).rows('--all') { [] }
              stub(Claude::Settings::Yes).new { yes }
              stub(yes).yes? { true }
              mock(Terminal).puts(Nobody::TEXT)
            end

            it('says to make one') { sut.call }
          end

          context 'when only a removed dude is left' do
            let(:words) { %w[ls] }
            let(:roster_rows) { {} }
            let(:yes) { Object.new }

            before do
              stub(registry).known { [] }
              stub(registry).removed { ['walter'] }
              stub(agents).rows('--all') { [] }
              stub(Claude::Settings::Yes).new { yes }
              stub(yes).yes? { false }
              mock(Terminal).puts(Nobody::YOLO)
            end

            it('says to start with yolo') { sut.call }
          end

          context 'when a dude is named exactly' do
            let(:words) { %w[@ nag] }
            let(:listing) { 'silo ⑂ nag' }

            before { mock(Terminal).puts('silo ⑂ nag') }

            it('prints the rows without a count') { sut.call }
          end

          context 'when a glob is given after the plural' do
            let(:words) { %w[ls kent*] }

            before do
              mock(dude_list).call(nil, forks: false, globs: ['kent*']) do
                'dude.kent'
              end
              mock(Terminal).puts('dude.kent')
            end

            it('prints only the rows the glob matches') { sut.call }
          end

          context 'when a type, a dom and a glob are given' do
            let(:words) { %w[dom rec forks *kent] }

            before do
              mock(dude_list).call(
                nil, forks: true, dom: 'rec', fork_globs: ['*kent']
              ) do
                'rec ⑂ kent'
              end
              mock(Terminal).puts('rec ⑂ kent')
            end

            it('prints the fork rows of the dom that match') { sut.call }
          end

          context 'when a type and a dude are given' do
            let(:words) { %w[forks @ nag] }

            before do
              mock(dude_list).call(nil, forks: true, dudes: ['nag']) do
                'silo ⑂ nag'
              end
              mock(Terminal).puts('silo ⑂ nag')
            end

            it('prints the fork rows with the dude') { sut.call }
          end

          context 'when the forks command is given' do
            let(:words) { %w[forks] }

            before do
              mock(renderer).new(anything, store, registry, struck: true) do
                dude_list
              end
              mock(dude_list).call(nil, forks: true) { 'oak ⑂ thorn' }
              mock(Terminal).puts('oak ⑂ thorn')
            end

            it('prints the gone forks struck') { sut.call }
          end

          context 'when the dom forks command is given' do
            let(:words) { %w[dom oak forks] }

            before do
              dont_allow(renderer)
                .new(anything, store, registry, struck: false)
              mock(renderer).new(anything, store, registry, struck: true) do
                dude_list
              end
              mock(dude_list).call(nil, forks: true, dom: 'oak') do
                'oak ⑂ thorn'
              end
              mock(Terminal).puts('oak ⑂ thorn')
            end

            it('prints the gone forks of the dom struck') { sut.call }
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
              mock(Terminal).puts('oak ⑂ thorn')
            end

            it('prints the gone forks of the solo struck') { sut.call }
          end

          context 'when the dom and type match no row' do
            let(:listing) { '' }

            before { dont_allow(Terminal).puts }

            it('prints nothing when the dom and type match no row') { sut.call }
          end

          context 'when the dom is removed and no row is left' do
            let(:words) { %w[dom elm] }
            let(:listing) { '' }

            before do
              stub(registry).all_doms { { 'elm' => { 'removed' => true } } }
              mock(Terminal).puts('unknown dom: elm')
            end

            it('says the removed dom is unknown') { sut.call }
          end

          context 'when the forks are listed and no row is left' do
            let(:words) { %w[forks] }
            let(:listing) { '' }

            before { mock(Terminal).puts('') }

            it 'prints an empty line when no row matches and no dom is given' do
              sut.call
            end
          end

          context 'when the dom and a dude match no row' do
            let(:words) { %w[dom rec @ nag] }
            let(:listing) { '' }

            before { dont_allow(Terminal).puts }

            it('prints nothing when the dom and a dude match') { sut.call }
          end

          context 'when two different doms are given' do
            let(:words) { %w[dom rec dom sun] }

            before { dont_allow(Terminal).puts }

            it('prints nothing when two different doms are given') { sut.call }

            context 'when the list has rows anyway' do
              let(:listing) { 'rec.one' }

              it('still prints nothing for two different doms') { sut.call }
            end
          end

          context 'when two different doms and a dude are given' do
            let(:words) { %w[dom rec dom sun @ nag] }

            before { dont_allow(Terminal).puts }

            it 'prints nothing when two different doms and a dude are given' do
              sut.call
            end
          end

          context 'when the dom is unknown' do
            let(:words) { %w[dom nope] }

            it 'exits 1 naming the dom' do
              expect { sut.call }.to raise_error(Refusal, 'unknown dom: nope')
            end
          end

          context 'when a type comes before an unknown dom' do
            let(:words) { %w[forks dom nope] }

            it 'exits 1 naming the dom' do
              expect { sut.call }.to raise_error(Refusal, 'unknown dom: nope')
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

            before do
              dont_allow(Dudes::Lists::Known).new
              mock(Terminal).puts('oak ⑂ thorn')
            end

            it('does not read the known names') { sut.call }
          end

          context 'when a removed dude that no row shows is named' do
            let(:words) { %w[@ otter] }

            before do
              stub(registry).known { ['otter'] }
              stub(registry).removed { ['otter'] }
              mock(Terminal).puts('0 dudes')
            end

            it('takes the hidden removed dude as a known name') { sut.call }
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

          context 'when every dude is named' do
            let(:words) { %w[all off] }

            it 'is the roster dudes, with no fork' do
              expect(sut.all_names).to eq(['sun.one'])
            end
          end

          context 'when a minus solo is known only to the registry rows' do
            let(:words) { %w[dom rec -solo heron] }

            before do
              stub(registry).known_rows { { 'heron' => { 'type' => 'solo' } } }
              dont_allow(Exact).refuse
              dont_allow(Terminal).puts
            end

            it('takes the solo as a known name') { sut.call }
          end

          context 'when the registry knows a dude that is not in its roster' do
            let(:words) { %w[@ otter] }

            before do
              stub(registry).known { ['otter'] }
              dont_allow(Exact).refuse
              mock(Terminal).puts('0 dudes')
            end

            it('takes the dude as a known name') { sut.call }
          end

          context 'when the registry has no dude but the parked store does' do
            let(:words) { %w[@ otter] }

            before do
              stub(parked).read do
                { 'otter' => { 'id' => 'a1', 'cwd' => '/x' } }
              end
              dont_allow(Exact).refuse
            end

            context 'when the list is shown' do
              before { mock(Terminal).puts('0 dudes') }

              it('takes the dude as a known name') { sut.call }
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
              let(:gone) do
                'otter is removed, bring it back with: dude otter on'
              end

              before do
                stub(registry).removed { ['otter'] }
                stub(registry).removed_rows { { 'otter' => { 'id' => 'o' } } }
                stub(Dudes::NoDude).named('otter', registry) do
                  StandardError.new(gone)
                end
              end

              context 'when the list has no row for it' do
                before { stub(dude_list).blocks { [] } }

                it 'names it as removed' do
                  expect { sut.all_names }.to raise_error(StandardError, gone)
                end
              end

              context 'when the list has its row' do
                before do
                  stub(dude_list).blocks { [['plum', [['otter', 'x']]]] }
                end

                it 'refuses the removed dude even when the list has its row' do
                  expect { sut.all_names }.to raise_error(StandardError, gone)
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

          context 'when the dude is in the trash' do
            let(:words) { %w[@ otter] }
            let(:gone) do
              'otter is removed, bring it back with: dude dom sun -rm'
            end

            before do
              stub(registry).trashed_rows { { 'otter' => { 'dom' => 'sun' } } }
              stub(registry).all_doms { { 'sun' => { 'removed' => true } } }
            end

            it 'names it as removed with its dom' do
              expect { sut.call }.to raise_error(Dudes::NoDude, gone)
            end
          end

          context 'when the dom and the dude are both unknown' do
            let(:words) { %w[@ nope dom nope] }
            let(:refusal) { raise_error(SystemExit, 'unknown dom: nope') }

            it 'checks the dom before the dude' do
              expect { sut.call }.to refusal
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

            context 'when a live dude has no row' do
              let(:blocks) { [['🎳 rec', [['nag', 'a'], ['gull', 'b']]]] }

              it('gives the live name') { expect(sut.dude_names).to eq %w[nag] }
            end

            context(
              'when the names are asked with the list without struck rows'
            ) do
              before do
                mock(renderer).new(
                  anything, anything, registry, struck: false
                ) { dude_list }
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

              before { stub(store).verify!(verb) { raise Refusal, text } }

              it 'reads the word as a dom name and exits 1' do
                expect { sut.call }.to raise_error(Refusal, text)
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
              mock(Terminal).puts('rec ⑂ one')
            end

            it('prints the waiting rows of the dom') { sut.call }
          end

          context 'when dudes and loops are given' do
            let(:words) { %w[ls loops] }

            before do
              mock(dude_list).call(nil, forks: false, sets: [['gamma']]) do
                'gamma'
              end
              mock(Terminal).puts('gamma')
            end

            it('prints the loop rows') { sut.call }
          end

          context 'when a don follows nags' do
            let(:words) { %w[nags don rec] }
            let(:don_name) { Object.new }

            before do
              stub(Dudes::Dom::DonName).new { don_name }
              stub(don_name).call { 'rec.one' }
              mock(dude_list)
                .call(nil, forks: false, sets: [['rec.one'], ['rec.one']]) do
                'rec.one'
              end
              mock(Terminal).puts('rec.one')
            end

            it('prints the rows of the don that has a nag') { sut.call }
          end

          context 'when a don is given with no filter' do
            let(:words) { %w[ls don rec] }
            let(:don_name) { Object.new }

            before do
              stub(Dudes::Dom::DonName).new { don_name }
              stub(don_name).call { 'rec.one' }
              mock(dude_list).call(nil, forks: false, sets: [['rec.one']]) do
                'rec.one'
              end
              mock(Terminal).puts('rec.one')
            end

            it('prints the rows of the don') { sut.call }
          end

          context 'when the don dom is unknown' do
            let(:words) { %w[nags don nope] }

            it 'exits 1 naming the dom' do
              expect { sut.call }.to raise_error(Refusal, 'unknown dom: nope')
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
              mock(Dudes::Lists::List)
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
              mock(Terminal).puts('elm.wren')
            end

            it('prints the rows the type does not keep') { sut.call }
          end

          context 'when the minus filters take out every row' do
            let(:words) { %w[solos -solos] }

            before { mock(Terminal).puts('0 dudes') }

            it('prints 0 dudes') { sut.call }
          end

          context 'when a minus dom is unknown' do
            let(:words) { %w[ls -dom nope] }

            it 'exits 1 naming the dom' do
              expect { sut.call }.to raise_error(Refusal, 'unknown dom: nope')
            end
          end
        end

        describe 'default sources' do
          let(:args) { [words, registry] }

          before do
            stub(Filters).sources { sources }
          end

          context 'when the loops filter is given' do
            let(:words) { %w[ls loops] }

            before do
              mock(dude_list).call(nil, forks: false, sets: [['gamma']]) do
                'gamma'
              end
              mock(Terminal).puts('gamma')
            end

            it('prints the loops rows') { sut.call }
          end

          context 'when the nags filter is given' do
            let(:words) { %w[ls nags] }

            before do
              mock(dude_list)
                .call(nil, forks: false, sets: [['rec.one']]) { 'rec.one' }
              mock(Terminal).puts('rec.one')
            end

            it('prints the nags rows') { sut.call }
          end

          context 'when the color filter is given' do
            let(:words) { %w[ls color] }
            let(:colored) { Object.new }
            let(:sources) { { 'color' => colored } }

            before do
              stub(colored).names { ['tan'] }
              mock(dude_list).call(nil, forks: false, sets: [['tan']]) { 'tan' }
              mock(Terminal).puts('tan')
            end

            it('prints the colored rows') { sut.call }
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
              expect { sut.blocks }.to raise_error(Refusal, 'unknown dom: nope')
            end
          end
        end

        describe '#gone_named?' do
          let(:words) { %w[@ otter] }

          before { stub(registry).removed { ['otter'] } }

          it('is true for a removed dude with no live row') do
            expect(sut.gone_named?).to be(true)
          end

          context 'when a dom is given' do
            let(:words) { %w[dom rec @ otter] }

            it('is false when the words name a dom') do
              expect(sut.gone_named?).to be(false)
            end
          end

          context 'when the removed dude is live' do
            before do
              stub(registry).removed_rows { { 'otter' => { 'id' => 'o' } } }
              stub(agents).rows('--all') do
                [{ 'name' => 'otter', 'sessionId' => 'x', 'state' => 'idle' }]
              end
            end

            it('is false when the removed dude has a live row') do
              expect(sut.gone_named?).to be(false)
            end
          end

          context 'when a name that is not removed is given beside it' do
            let(:words) { %w[@ otter @ rec.one] }

            it('is false when another dude is named') do
              expect(sut.gone_named?).to be(false)
            end
          end

          context 'when the dude is in the trash' do
            before do
              stub(registry).removed { [] }
              stub(registry).trashed { ['otter'] }
            end

            it('is true for a dude in the trash') do
              expect(sut.gone_named?).to be(true)
            end
          end

          context 'when a dude of the name is on the roster' do
            before do
              stub(registry).removed { [] }
              stub(registry).trashed { ['otter'] }
              stub(registry).roster { roster_rows.merge('otter' => {}) }
            end

            it('is false') { expect(sut.gone_named?).to be(false) }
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
    end
  end
end
