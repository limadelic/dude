require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/creation'

module Dude
  module Dudes
    module Birth
      describe Creation do
        NoAccess = Claude::Failure::NoAccess
        around do |example|
          example.run
        rescue SystemExit
          raise 'the call exited'
        end

        let(:sut) { described_class.new(name, dom, registry, color, kit) }
        let(:name) { 'robin' }
        let(:color) { nil }
        let(:dom) { { 'name' => dom_name, 'path' => folder } }
        let(:dom_name) { 'fig' }
        let(:folder) { '/fixture/dom/fig' }
        let(:path) { "#{folder}/.claude/silos/robin" }
        let(:walter) { '/plum/.claude/dudes/walter' }
        let(:id) { '1f23195b-1111-4222-8333-444455556666' }
        let(:registry) { Object.new }
        let(:removed) { [] }
        let(:kit) { Object.new }
        let(:choice) { Object.new }
        let(:twin) { nil }
        let(:taken) { false }
        let(:written) { true }
        let(:trouble) { nil }
        let(:home_trouble) { nil }
        let(:home) { Object.new }
        let(:jobs) { Object.new }
        let(:row) do
          { 'id' => id, 'dom' => dom_name, 'type' => 'solo', 'home' => path }
        end

        def made(&action)
          mock(Terminal).puts('made: robin')
          action.call
        end

        def exits(text, &action)
          mock(Terminal).puts(text)
          mock(Terminal).exit(1) { raise SystemExit }
          expect { action.call }.to raise_error(SystemExit)
        end

        before do
          stub(registry).removed { removed }
          stub(kit).choice(dom, folder) { choice }
          stub(choice).twin('robin') { twin }
          stub(home).path { path }
          stub(kit).idol_color { nil }
          stub(Files).exist?(path) { false }
        end

        def opens
          mock(Hush).run { |&block| block.call }
          fetches
        end

        def fetches
          mock(Jobs).new('robin') { jobs }
          mock(Home).new(folder, dom_name, 'robin') { home }
        end

        def begins
          opens
          reserves
        end

        def reserves
          mock(kit).claim('robin', row.merge('id' => nil)) { true }.ordered
          mock(jobs).note.ordered
          mock(home).make.ordered
        end

        def starts
          begins
          launches
        end

        def launches
          mock(kit).start('robin', folder, path) { id }.ordered
          mock(kit).add('robin', row).ordered
          waits
        end

        def waits = mock(kit).written?(id) { written }.ordered

        def places = mock(kit).place(dom_name, 'robin').ordered

        def undoes
          mock(Hush).quiet.ordered
          drops
          discards
          mock(jobs).drop.ordered
        end

        def drops = mock(kit).drop('robin') { raise trouble if trouble }.ordered

        def discards
          mock(home).discard { raise home_trouble if home_trouble }.ordered
        end

        def breaks(error)
          begins
          mock(kit).start('robin', folder, path) { raise(*error) }.ordered
          undoes
        end

        shared_examples 'a failed start' do |text, *error|
          before do
            breaks(error)
            dont_allow(kit).written?
          end

          it('says why, exits 1 and undoes it') { exits(text) { sut.call } }
        end

        describe '#call' do
          before { stub(choice).taken?('robin') { taken } }

          context 'when all goes well' do
            before do
              starts
              places
            end

            it('makes the dude and places it') { made { sut.call } }

            context 'when the dom is a fork' do
              let(:dom_name) { 'fig ⑂ feat' }

              it('places it in the fork') { made { sut.call } }
            end
          end

          context 'when the call gets no name' do
            let(:name) { nil }

            before { stub(choice).free { 'robin' } }

            context 'when the free name has no twin' do
              before do
                starts
                places
              end

              it('makes the free name') { made { sut.call } }
            end

            context 'when the free name has a twin' do
              let(:twin) { 'Robin' }

              before do
                stub(choice).taken?('Robin') { false }
                mock(kit).aside('Robin').ordered
                starts
                places
              end

              it('sets its twin aside') { made { sut.call } }
            end
          end

          context 'when there is no color' do
            before do
              starts
              places
              dont_allow(kit).paint
            end

            it('paints nothing') { made { sut.call } }
          end

          context 'when the idol of the name has a color' do
            before do
              stub(kit).idol_color('robin') { 'green' }
              starts
              mock(kit).paint(id, 'green') { true }.ordered
              places
            end

            it('paints it with its idol color') { made { sut.call } }
          end

          context 'when the dude is not placed' do
            before do
              starts
              mock(kit).place('fig', 'robin') { raise 'no room' }.ordered
              undoes
            end

            it('says only why') { exits('no room') { sut.call } }
          end

          context 'when the transcript does not come in time' do
            let(:written) { false }
            let(:text) { 'the session did not start' }

            before do
              starts
              dont_allow(kit).place
              undoes
            end

            it('undoes it') { exits(text) { sut.call } }
          end

          context 'when the start fails' do
            it_behaves_like 'a failed start', 'no room',
              Claude::Failure::Failed, 'no room'
          end

          context 'when claude gives no trust' do
            it_behaves_like 'a failed start',
              'Workspace not trusted. Run `claude` once.',
              Claude::Failure::Failed,
              'Workspace not trusted. Run `claude` once.'
          end

          context 'when the human stops the start' do
            it_behaves_like 'a failed start', 'interrupted', Interrupt
          end

          context 'when the hush itself is stopped' do
            def interrupted(hush)
              mock(hush).run do |&block|
                block.call
                hush.fire('INT')
              end
            end

            before do
              interrupted(Hush)
              mock(Hush).quiet
              mock(Terminal).puts('made: robin')
              fetches
              reserves
              launches
              places
            end

            it('lets the stop out') do
              expect { sut.call }.to raise_error(Interrupt)
            end
          end

          context 'when the step raises an error that is not of claude' do
            it_behaves_like 'a failed start', 'unexpected token',
              Files::Broken, 'unexpected token'
          end

          context 'when a write is denied' do
            let(:access) { Object.new }

            before do
              stub(access).message { 'closed' }
              mock(NoAccess).new(is_a(Files::Refused)) { access }
            end

            it_behaves_like 'a failed start', 'closed',
              Files::Refused, '/plum/.claude'
          end

          context 'when claude is not on the path' do
            before { breaks([Claude::Failure::Missing]) }

            it('undoes it') do
              expect { sut.call }.to raise_error(Claude::Failure::Missing)
            end
          end

          context 'when the row does not go away in the undo' do
            let(:trouble) { 'no roster' }

            before { breaks([Interrupt]) }

            it('undoes the rest') do
              expect { sut.call }.to raise_error(trouble)
            end
          end

          context 'when the home does not go away in the undo' do
            let(:home_trouble) { 'no home' }

            before { breaks([Interrupt]) }

            it('drops the jobs') do
              expect { sut.call }.to raise_error(home_trouble)
            end
          end

          context 'when the row and the home both fail in the undo' do
            let(:trouble) { 'no roster' }
            let(:home_trouble) { 'no home' }

            before { breaks([Interrupt]) }

            it('raises the row error') do
              expect { sut.call }.to raise_error(trouble)
            end
          end

          context 'when there is a color' do
            let(:color) { 'orange' }

            before { starts }

            context 'when the paint works' do
              before do
                mock(kit).paint(id, 'orange') { true }.ordered
                places
              end

              it('paints it, then places it') { made { sut.call } }
            end

            context 'when the paint fails' do
              let(:text) { 'robin has no session' }

              before do
                mock(kit).paint(id, 'orange') { false }.ordered
                dont_allow(kit).place
                undoes
              end

              it('undoes it') { exits(text) { sut.call } }
            end
          end

          context 'when the name is taken' do
            let(:taken) { true }
            let(:text) { 'robin is there already' }

            before do
              stub(Hush).quiet
              dont_allow(Jobs).new
              dont_allow(home).make
              dont_allow(kit).start
              dont_allow(kit).add
            end

            it('makes nothing') { exits(text) { sut.call } }

            context 'when a removed dude has the name too' do
              let(:removed) { ['robin'] }

              before { dont_allow(kit).trash('robin') }

              it('leaves him there') { exits(text) { sut.call } }
            end
          end

          context 'when the claim is refused' do
            let(:text) { 'robin is there already' }

            before do
              mock(Hush).run { |&block| block.call }
              mock(Home).new(folder, dom_name, 'robin') { home }
              mock(kit).claim('robin', row.merge('id' => nil)) { false }
              dont_allow(Jobs).new
              dont_allow(home).make
              dont_allow(kit).start
              dont_allow(kit).add
              dont_allow(kit).drop
              dont_allow(Hush).quiet
            end

            it('says it is there already') { exits(text) { sut.call } }
          end

          context 'when a removed dude has the name' do
            let(:removed) { ['robin'] }

            before do
              mock(kit).trash('robin').ordered
              starts
              places
            end

            it('trashes him first') { made { sut.call } }
          end

          context 'when a removed dude has the name and his home stays' do
            let(:removed) { ['robin'] }

            before do
              mock(kit).trash('robin')
              stub(Home).new(folder, dom_name, 'robin') { home }
              stub(Files).exist?(path) { true }
              stub(Files).entries(path) { ['CLAUDE.md'] }
              dont_allow(kit).start
            end

            it('says the name is there') do
              exits('robin is there already') { sut.call }
            end
          end

          context 'when a twin of the name is held' do
            let(:twin) { 'Robin' }
            let(:text) { 'Robin is there already' }

            before do
              stub(choice).taken?('Robin') { true }
              dont_allow(kit).aside
              dont_allow(home).make
              dont_allow(kit).start
              dont_allow(kit).add
            end

            it('says the twin is there') { exits(text) { sut.call } }
          end

          context 'when a twin of the name is free' do
            let(:twin) { 'Robin' }

            before do
              stub(choice).taken?('Robin') { false }
              mock(kit).aside('Robin').ordered
              starts
              places
            end

            it('sets the twin aside first') { made { sut.call } }
          end

          context 'when a removed dude comes before him' do
            let(:removed) { ['eve', 'robin'] }

            before do
              mock(kit).trash('robin')
              starts
              places
            end

            it('trashes him first') { made { sut.call } }
          end

          context 'when there is no dom' do
            let(:dom) { nil }
            let(:dom_name) { nil }
            let(:folder) { '/plum' }
            let(:row) { { 'id' => id, 'type' => 'solo', 'home' => path } }

            before do
              stub(Env).here { walter }
              stub(Place).start(walter) { '/plum' }
              starts
              dont_allow(kit).place
            end

            it('makes it with no dom') { made { sut.call } }

            context 'when there is a color' do
              let(:color) { 'orange' }

              before { mock(kit).paint(id, 'orange') { true }.ordered }

              it('paints the solo orange') { made { sut.call } }
            end
          end

          context 'when the home folder has only locals of forks' do
            before do
              stub(Files).exist?(path) { true }
              stub(Files).entries(path) { ['CLAUDE.local.kit.md'] }
              starts
              places
            end

            it('makes the dude in it') { made { sut.call } }
          end
        end

        describe '#name' do
          it('is the name given') { expect(sut.name).to eq('robin') }

          context 'when no name is given' do
            let(:name) { nil }

            before { mock(choice).free { 'dude1' } }

            it('is a free name') { expect(sut.name).to eq('dude1') }
          end
        end

        describe '#folder' do
          it('is the folder of the dom') { expect(sut.folder).to eq(folder) }

          context 'when the dom has a label' do
            let(:dom) do
              {
                'name' => dom_name, 'path' => folder,
                'label' => '~/dom/fig  🔴'
              }
            end

            it('is the label of the dom expanded') do
              expect(sut.folder).to eq(File.expand_path('~/dom/fig  🔴'))
            end
          end

          context 'when there is no dom' do
            let(:dom) { nil }

            before do
              stub(Env).here { '/plum/.claude/dudes/walter' }
              mock(Place).start('/plum/.claude/dudes/walter') { '/plum' }
            end

            it('is the folder of the terminal') do
              expect(sut.folder).to eq('/plum')
            end

            context 'when the home is made' do
              before { mock(Home).new('/plum', nil, 'robin') { home } }

              it('is the home of the kit') do
                expect(sut.send(:home)).to be(home)
              end
            end
          end
        end

        describe '#home' do
          context 'when the dom has a label' do
            let(:dom) do
              {
                'name' => dom_name, 'path' => folder,
                'label' => '~/dom/fig  🔴'
              }
            end

            before { mock(Home).new(folder, dom_name, 'robin') { home } }

            it('is below the path') { expect(sut.send(:home)).to be(home) }
          end
        end

        describe 'the default kit' do
          let(:bare) { described_class.new(name, dom, registry, color) }

          before { mock(Kit).new(registry) { kit } }

          it('takes registry') { bare }
        end

        describe '#place' do
          let(:dom) { nil }

          before { dont_allow(kit).place }

          it('places nothing with no dom') do
            expect(sut.send(:place)).to be_nil
          end
        end

        describe '#blocked' do
          let(:held) { true }

          before { stub(choice).taken?('Robin') { held } }

          it('is nobody with no twin') { expect(sut.blocked).to be_nil }

          context 'when a twin has the name in other letters' do
            let(:twin) { 'Robin' }

            it('is the twin') { expect(sut.blocked).to eq('Robin') }

            context 'when the twin is free' do
              let(:held) { false }

              it('is nobody') { expect(sut.blocked).to be_nil }
            end
          end
        end
      end
    end
  end
end

module Dude
  module Dudes
    module Birth
      describe Creation, 'when call asks for the choice' do
        let(:sut) { described_class.new('robin', dom, registry, nil, kit) }
        let(:registry) { Object.new }
        let(:folder) { '/fixture/dom/fig' }
        let(:dom) { { 'name' => 'fig', 'path' => folder } }
        let(:kit) { Object.new }
        let(:choice) { Object.new }

        before do
          mock(kit).choice(dom, folder) { choice }.once
          stub(choice).twin('robin') { nil }
          stub(choice).taken?('robin') { true }
          mock(Terminal).puts('robin is there already')
          mock(Terminal).exit(1) { raise SystemExit }
        end

        it('makes one choice') do
          expect { sut.call }.to raise_error(SystemExit)
        end
      end
    end
  end
end
