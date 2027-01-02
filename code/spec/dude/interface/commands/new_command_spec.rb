require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/interface/commands/new_command'

module Dude
  module Interface
    module Commands
      describe NewCommand do
        let(:sut) { described_class.new(words, registry) }
        let(:words) { %w[new solo robin dom fig] }
        let(:registry) { Object.new }
        let(:store) { Object.new }
        let(:creation) { Object.new }
        let(:fig) { { 'name' => 'fig', 'path' => '/fixture/dom/fig' } }
        let(:doms) { [fig] }
        let(:on_home) { nil }
        let(:unknown) { 'unknown dom: gecko' }
        let(:agents) { Object.new }
        let(:live) { [] }
        let(:parked) { Object.new }
        let(:off) { {} }
        let(:removed) { [] }
        let(:rows) { {} }
        let(:parentage) { Object.new }
        let(:caller_local) { Object.new }
        let(:targets) { Object.new }
        let(:selection) { Object.new }
        let(:roster) { Object.new }
        let(:otter) { Dudes::Moves::MoveTarget.new('otter', 'o1', 'fig') }
        let(:refused) { Dudes::NoDude }
        let(:hint) do
          "run this in a dude's session, with ! in front, " \
            'or type: dude NAME new fork zorro'
        end

        before do
          stub(Dudes::Dom::Store).new(registry) { store }
          stub(store).load { doms }
          stub(Claude::Agents).new { agents }
          stub(agents).rows('--all') { live }
          stub(Dudes::Sleep::Parked).new { parked }
          stub(parked).read { off }
          stub(registry).removed { removed }
          stub(registry).roster { rows }
          stub(registry).known_rows { rows }
          stub(registry).parentage { parentage }
          stub(Target::Targets).new(words, registry) { targets }
          stub(Target::Selection).new(words, registry) { selection }
          stub(Dudes::Roster).new { roster }
          stub(store).on_home { on_home }
        end

        def run_sut
          sut.call
        rescue SystemExit => error
          error
        end

        def solo_made(name, dom, color, maker = creation)
          mock(store).open!('fig') if dom
          mock(Dudes::Birth::Creation).new(name, dom, registry, color) { maker }
          mock(maker).call
        end

        def caller_named(name, row)
          stub(Local::CallerLocal).new(registry) { caller_local }
          stub(caller_local).name { name }
          stub(caller_local).row? { row }
        end

        def caller_in(dom)
          stub(Local::CallerLocal).new(registry) { caller_local }
          stub(caller_local).dom { dom }
        end

        shared_examples 'the usage' do
          before do
            caller_in(nil)
            mock(Terminal).warn(Usage::TEXT)
            mock(Terminal).exit(1) { raise SystemExit.new(1) }
            dont_allow(Dudes::Birth::Creation).new
            dont_allow(Dudes::Dom::Creation).new
            dont_allow(Dudes::Dom::ForkCreation).new
          end

          it('prints the usage') { run_sut }
          it('exits 1') { expect(run_sut.status).to eq(1) }
        end

        shared_examples 'an unknown dom' do
          before do
            mock(store).open!('gecko') { raise Refusal, unknown }
          end

          it('names the dom') { expect(run_sut.message).to eq(unknown) }
          it('exits 1') { expect(run_sut.status).to eq(1) }
        end

        context 'when the solo is named in a dom' do
          before { solo_made('robin', fig, nil) }

          it('makes the solo of the dom') { run_sut }
        end

        context 'when the dom is in front' do
          let(:words) { %w[dom fig new solo robin] }

          before { solo_made('robin', fig, nil) }

          it('makes the solo of the dom') { run_sut }
        end

        context 'when the name is in the dom of the caller' do
          let(:words) { %w[new robin] }

          before do
            caller_in('fig')
            solo_made('robin', fig, nil)
          end

          it('makes the solo of the caller dom') { run_sut }
        end

        context 'when the name is in front of the dom' do
          let(:words) { %w[new robin dom fig] }

          before { solo_made('robin', fig, nil) }

          it('makes the solo of the dom after the name') { run_sut }
        end

        context 'when the name has a color and the caller has the dom' do
          let(:words) { %w[new robin color orange] }

          before do
            caller_in('fig')
            solo_made('robin', fig, 'orange')
          end

          it('makes the solo of the caller dom with the color') { run_sut }
        end

        context 'when the default name has a color' do
          let(:words) { %w[new color blue] }

          before do
            caller_in('fig')
            solo_made(nil, fig, 'blue')
          end

          it('makes the default dude of the caller dom with the color') do
            run_sut
          end
        end

        context 'when the caller has no dom' do
          let(:words) { %w[new robin] }
          let(:free) { Object.new }

          before do
            caller_in(nil)
            solo_made('robin', nil, nil, free)
            dont_allow(store).open!
          end

          it('makes the solo with no dom') { run_sut }
        end

        context 'when the name has a color and the caller has no dom' do
          let(:words) { %w[new robin color orange] }
          let(:free) { Object.new }

          before do
            caller_in(nil)
            solo_made('robin', nil, 'orange', free)
            dont_allow(store).open!
          end

          it('makes the solo with no dom and the color') { run_sut }
        end

        context 'when the caller is in the home with no dom' do
          let(:words) { %w[new robin] }
          let(:on_home) { 'dude' }
          let(:home) { { 'name' => 'dude', 'path' => '/fixture/home' } }
          let(:doms) { [fig, home] }

          before do
            caller_in(nil)
            mock(store).open!('dude')
            mock(Dudes::Birth::Creation)
              .new('robin', home, registry, nil) { creation }
            mock(creation).call
          end

          it('makes the solo of the dom on the home') { run_sut }
        end

        context 'when the caller is a fork with no dom' do
          let(:words) { %w[new robin] }
          let(:session) { Object.new }

          before do
            stub(Claude::Session).current { session }
            stub(session).name { 'wren ⑂ tern' }
            stub(parentage).dom('wren ⑂ tern') { 'fig' }
            solo_made('robin', fig, nil)
          end

          it('makes the solo of the dom of the parent') { run_sut }
        end

        context 'when a dom is made with its emoji' do
          let(:words) { %w[new dom zulu 🦓] }
          let(:zulu) { Object.new }

          before do
            stub(Dudes::Dom::Creation).new('zulu', '🦓', registry) { zulu }
          end

          context 'when the dom is made' do
            before { mock(zulu).call }

            it('makes the dom') { run_sut }
          end

          context 'when no solo is made' do
            before do
              stub(zulu).call
              dont_allow(Dudes::Birth::Creation).new
            end

            it('makes no solo') { run_sut }
          end
        end

        context 'when a fork of a dom is made' do
          let(:words) { %w[new dom fig ⑂ feat] }
          let(:feat) { 'fig ⑂ feat' }
          let(:fork) { Object.new }

          before do
            stub(store).open!('fig')
            stub(Dudes::Dom::ForkCreation).new(feat, registry) { fork }
          end

          context 'when the fork is made' do
            before { mock(fork).call }

            it('makes the fork of the dom') { run_sut }
          end

          context 'when no plain dom is made' do
            before do
              stub(fork).call
              dont_allow(Dudes::Dom::Creation).new
            end

            it('makes no plain dom') { run_sut }
          end
        end

        context 'when the fork name is one quoted word' do
          let(:words) { ['new', 'dom', 'fig ⑂ feat'] }
          let(:fork) { Object.new }

          before do
            stub(store).open!('fig')
            stub(Dudes::Dom::ForkCreation).new('fig ⑂ feat', registry) { fork }
            mock(fork).call
          end

          it('makes the fork of the dom') { run_sut }
        end

        context 'when the fork has an unknown dom' do
          let(:words) { %w[new dom gecko ⑂ feat] }

          before { dont_allow(Dudes::Dom::ForkCreation).new }

          it_behaves_like 'an unknown dom'
        end

        context 'when the name has a fork mark' do
          let(:words) { %w[new solo robin ⑂ feat dom fig] }

          before { solo_made('robin ⑂ feat', fig, nil) }

          it('makes the solo with the three word name') { run_sut }
        end

        context 'when the dom is unknown' do
          let(:words) { %w[new solo robin dom gecko] }

          before { dont_allow(Dudes::Birth::Creation).new }

          it_behaves_like 'an unknown dom'
        end

        context 'when the dom is one of several' do
          let(:oak) { { 'name' => 'oak', 'path' => '/fixture/dom/oak' } }
          let(:elm) { { 'name' => 'elm', 'path' => '/fixture/dom/elm' } }
          let(:doms) { [oak, fig, elm] }

          before { solo_made('robin', fig, nil) }

          it('makes the solo in the dom named fig') { run_sut }
        end

        context 'when the solo has a color' do
          let(:words) { %w[new solo robin dom fig color orange] }

          before { solo_made('robin', fig, 'orange') }

          it('makes the solo of the dom with the color') { run_sut }
        end

        [
          %w[new solo robin color orange dom fig],
          %w[dom fig new solo robin color orange]
        ].each do |sentence|
          context "when the color is in the sentence #{sentence.join(' ')}" do
            let(:words) { sentence }

            before { solo_made('robin', fig, 'orange') }

            it('makes the solo of the dom with the color') { run_sut }
          end
        end

        context 'when the name of the solo is three words and has a color' do
          let(:words) { %w[new solo robin ⑂ feat color orange dom fig] }

          before { solo_made('robin ⑂ feat', fig, 'orange') }

          it('makes the solo with three word name and the color') { run_sut }
        end

        [
          %w[new fork],
          %w[new solo robin],
          %w[new solo robin dom fig dom oak],
          %w[new solo robin -dom fig],
          %w[new dom zulu],
          %w[new dom zulu 🦓 gull],
          ['new', 'dom', 'zulu ⑂ feat', '🦓'],
          %w[new dom zulu ⑂ feat 🦓],
          %w[new dom fig ⑂ feat 🦓],
          ['new', 'dom', 'fig ⑂ feat', '🦓'],
          %w[new dom fig ⑂ feat extra],
          %w[dom fig new dom zulu 🦓],
          %w[dom fig new solo robin color gren],
          %w[dom fig new solo robin color],
          %w[dom fig new solo robin color orange please],
          %w[new solo robin color gren dom fig],
          %w[new solo robin dom fig color gren],
          %w[new solo robin color dom fig],
          %w[new solo robin please]
        ].each do |sentence|
          context "when the sentence is #{sentence.inspect}" do
            let(:words) { sentence }

            it_behaves_like 'the usage'
          end
        end

        context 'when a fork is named in the set' do
          let(:words) { %w[@ dew new fork kit] }
          let(:named) { Object.new }
          let(:refusal) { 'dew is a fork' }

          before do
            mock(Target::Named).new(anything, registry) { named }
            mock(named).refuse { raise Refusal, 'dew is a fork' }
          end

          before do
            stub(targets).call { [otter] }
            dont_allow(Dudes::Birth::Forks::NewForks).new
          end

          it('refuses it') { expect { sut.call }.to raise_error(Refusal) }
          it('says the refusal') { expect(run_sut.message).to eq(refusal) }
        end

        context 'when a dude types new fork with no name' do
          let(:words) { %w[new fork zorro] }
          let(:own) { %w[@ otter new fork zorro] }
          let(:listed) { Object.new }
          let(:forks) { Object.new }

          before do
            caller_named('otter', true)
            stub(Target::Targets).new(own, registry) { targets }
            stub(targets).call { [otter] }
            stub(Target::Named).new(anything, registry) { listed }
            stub(listed).refuse
            stub(Target::Selection).new(own, registry) { selection }
            stub(selection).call
            mock(Dudes::Birth::Forks::NewForks)
              .new([otter], 'zorro', registry) { forks }
            stub(forks).call { [] }
          end

          it('makes the fork of the caller') { run_sut }
        end

        context 'when the session is no dude' do
          let(:words) { %w[new fork zorro] }
          before { caller_named(nil, false) }

          it('refuses') { expect { sut.call }.to raise_error(refused, hint) }
        end

        context 'when new fork is given a set' do
          let(:words) { %w[@ otter new fork kit] }
          let(:forks) { Object.new }
          let(:refused) { [] }
          let(:named) { Object.new }

          before do
            stub(targets).call { [otter] }
            stub(selection).call
            stub(Target::Named).new(anything, registry) { named }
            stub(named).refuse
            stub(Dudes::Birth::Forks::NewForks)
              .new([otter], 'kit', registry) { forks }
            stub(forks).call { refused }
          end

          context 'when the forks are made' do
            before do
              mock(Dudes::Birth::Forks::NewForks)
                .new([otter], 'kit', registry) { forks }
            end

            it('calls NewForks with the dudes and the suffix') { sut.call }
          end

          context 'when the set and the forks print' do
            before do
              mock(selection).call.ordered
              mock(forks).call.ordered { refused }
            end

            it('prints the set before it forks') { sut.call }
          end

          context 'when NewForks gives back a refused dude' do
            let(:refused) { [otter] }

            it('exits 1') { expect(run_sut.status).to eq(1) }
          end
        end
      end
    end
  end
end
