require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/target/selection'
require_relative '../../../../lib/dude/dudes/talk/loops/nag_list'
require_relative '../../../../lib/dude/dudes/talk/loops/list'
require_relative '../../../../lib/dude/dudes/lists/colored'

module Dude
  module Interface
    module Target
      describe Selection do
        Known = Dudes::Lists::Known

        let(:sut) { described_class.new(*args, renderer: renderer) }
        let(:args) { [words, registry, sources] }
        let(:words) { %w[dom rec forks] }
        let(:registry) { Object.new }
        let(:store) { Object.new }
        let(:agents) { Object.new }
        let(:parked) { Object.new }
        let(:known) { Object.new }
        let(:names) { %w[nag otter rec.one sun.one] }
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
          stub(registry).all_doms { {} }
          stub(registry).known_rows { roster_rows }
          stub(registry).trashed { [] }
          stub(Known).new { known }
          stub(known).names { names }
          stub(known).hidden { [] }
          stub(known).removed { [] }
          stub(known).dude? { |name| names.include?(name) }
          stub(store).verify!
          stub(store).verify!('nope') { raise Refusal, 'unknown dom: nope' }
          stub(Dudes::Dom::Store).new { store }
          stub(Claude::Agents).new { agents }
          stub(Dudes::Sleep::Parked).new { parked }
          stub(parked).read { {} }
          stub(renderer).new { dude_list }
          stub(dude_list).call { listing }
          stub(nags).names { waiting.map(&:first) }
          stub(loops).names { looping.map(&:first) }
        end

        describe '#call' do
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
              stub(known).names { [] }
              stub(Claude::Settings::Yes).new { yes }
              stub(yes).yes? { true }
              mock(Terminal).puts(Nobody::TEXT)
            end

            it('says to make one') { sut.call }

            context 'when the list is made' do
              let(:made) { [] }

              before do
                stub(Known).new do
                  made << registry
                  known
                end
                sut.call
              end

              it('makes Known once') { expect(made.size).to eq(1) }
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
              mock(Terminal).puts('rec ⑂ kent')
            end

            it('prints the fork rows of the dom that match') { sut.call }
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

          context 'when two different doms are given' do
            let(:words) { %w[dom rec dom sun] }

            before { dont_allow(Terminal).puts }

            context 'when the list has rows anyway' do
              let(:listing) { 'rec.one' }

              it('still prints nothing for two different doms') { sut.call }
            end
          end

          context 'when the dom is unknown' do
            let(:words) { %w[dom nope] }

            it 'exits 1 naming the dom' do
              expect { sut.call }.to raise_error(Refusal, 'unknown dom: nope')
            end
          end

          context 'when a removed dude with no live row is in the list' do
            let(:words) { %w[forks] }

            before do
              stub(known).hidden { ['otter'] }
              stub(dude_list).blocks { [['plum', [['otter', 'x']]]] }
            end

            it 'leaves the hidden removed dude out of all names' do
              expect(sut.all_names).to eq([])
            end
          end

          context 'when every dude is named' do
            let(:words) { %w[all off] }

            before { stub(known).dudes { ['sun.one'] } }

            it 'is the roster dudes, with no fork' do
              expect(sut.all_names).to eq(['sun.one'])
            end
          end

          context 'when the registry has no dude but the parked store does' do
            let(:words) { %w[@ otter] }

            before do
              stub(parked).read do
                { 'otter' => { 'id' => 'a1', 'cwd' => '/x' } }
              end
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
                stub(known).hidden { ['otter'] }
                stub(Dudes::NoDude).named('otter', registry) do
                  StandardError.new(gone)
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

          before { stub(known).hidden { ['otter'] } }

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
            before { stub(known).hidden { [] } }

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
              stub(known).hidden { [] }
              stub(registry).trashed { ['otter'] }
            end

            it('is true for a dude in the trash') do
              expect(sut.gone_named?).to be(true)
            end
          end

          context 'when a dude of the name is on the roster' do
            before do
              stub(known).hidden { [] }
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
