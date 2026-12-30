require_relative '../../../spec_helper'
require 'dude/start/uninstall/dom_links'

module Dude
  module Start
    describe Uninstall::DomLinks do
      let(:dom) { '/roster/dom' }
      let(:folder) { '/roster/folder' }
      let(:made) do
        { 'ann' => { 'label' => '~/dom/ann  🐶', 'path' => '/code' } }
      end
      let(:gone) { { 'ann' => { 'home' => '/h/ann', 'dom' => 'ann' } } }
      let(:fork) { 'ann⑂fast' }
      let(:fork_row) do
        { 'label' => "~/dom/#{fork}", 'path' => '/code', 'parent' => 'ann' }
      end
      let(:unread) { [[], [], ["#{dom} (cannot read)"]] }

      before do
        %w[
          / /h /h/ann /h/bob /elsewhere /code /nowhere /nowhere-else /roster
          /roster/ann /roster/dom /roster/dom/ann /roster/dom/alias/ann
          /roster/folder /roster/folder/ann
        ].each { stub(Files).real(_1) { nil } }
      end

      def at(name) = File.join(dom, name)

      def sut(doms = made, rows = gone, names = ['ann'])
        described_class.new(dom, folder, doms, rows, names)
      end

      def folder_has(*names)
        stub(Files).directory?(dom) { true }
        stub(Files).readable?(dom) { true }
        stub(Files).executable?(dom) { true }
        stub(Files).children(dom) { names }
      end

      def stub_moves(*names, ok: true)
        names.each do |name|
          stub(Uninstall::Mover)
            .move(at(name), File.join(folder, 'dom', name)) { ok }
        end
      end

      def entry(name, target)
        stub(Files).exist?(at(name)) { true }
        stub(Files).symlink?(at(name)) { true }
        stub(Files).readlink(at(name)) { target }
      end

      def plain(name)
        stub(Files).exist?(at(name)) { true }
        stub(Files).symlink?(at(name)) { false }
      end

      def absent(name)
        stub(Files).exist?(at(name)) { false }
        stub(Files).symlink?(at(name)) { false }
      end

      def made_links
        folder_has('ann', 'ann  🐶')
        entry('ann', '/code')
        entry('ann  🐶', 'ann')
      end

      context 'with both links of a dom and no staying dude' do
        before { made_links }

        let(:plan) { sut.plan }
        let(:moves) { [['ann', 'ann'], ['ann  🐶', 'ann']] }

        it('leaves the dom name') { expect(plan.leaving).to eq ['ann'] }
        it('moves both links') { expect(plan.moves).to eq moves }
        it('names nothing') { expect(plan.notes).to eq [] }
      end

      context 'when both links move' do
        before do
          made_links
          mock(Uninstall::Mover)
            .move(at('ann'), File.join(folder, 'dom', 'ann')) { true }
          mock(Uninstall::Mover).move(
            at('ann  🐶'), File.join(folder, 'dom', 'ann  🐶')
          ) { true }
          stub(Files).empty?(dom) { true }
          mock(Files).rmdir(dom)
        end

        let(:result) { sut.move(sut.plan) }

        it('returns no failures') { expect(result).to eq [[], []] }
      end

      context 'when a user file is in the dom' do
        before do
          made_links
          stub_moves('ann', 'ann  🐶')
          stub(Files).empty?(dom) { false }
          dont_allow(Files).rmdir
        end

        it('keeps the dom folder') { sut.move(sut.plan) }
      end

      context 'when the dom is not in the roster' do
        before do
          made_links
          dont_allow(Uninstall::Mover).move
        end

        let(:plan) { sut({}, gone, ['ann']).plan }

        it('plans no move') { expect(plan.moves).to eq [] }
        it('keeps the link') { expect(plan.notes).to eq [] }
      end

      context 'with a second dom after a note' do
        let(:doms) { made.merge('bob' => { 'path' => '/b' }) }

        before do
          folder_has('ann', 'ann  🐶', 'bob')
          entry('ann', '/elsewhere')
          entry('ann  🐶', 'ann')
          absent('bob')
        end

        it('leaves the second dom') do
          expect(sut(doms).plan.leaving).to eq ['bob']
        end
      end

      context 'when both links are missing' do
        before do
          folder_has
          absent('ann')
          absent('ann  🐶')
        end

        let(:plan) { sut.plan }

        it('leaves the dom name') { expect(plan.leaving).to eq ['ann'] }
        it('plans no move') { expect(plan.moves).to eq [] }
      end

      context 'when the dom has a path and no label' do
        before do
          folder_has('ann')
          entry('ann', '/code')
        end

        let(:plan) { sut({ 'ann' => { 'path' => '/code' } }).plan }

        it('leaves the row') { expect(plan.leaving).to eq ['ann'] }
        it('moves the path link') { expect(plan.moves).to eq [['ann', 'ann']] }
        it('names nothing') { expect(plan.notes).to eq [] }
      end

      context 'when the dom has a label and no path' do
        before do
          folder_has('ann  🐶')
          entry('ann  🐶', 'ann')
        end

        let(:plan) { sut({ 'ann' => { 'label' => '~/dom/ann  🐶' } }).plan }
        let(:moves) { [['ann  🐶', 'ann']] }

        it('leaves the row') { expect(plan.leaving).to eq ['ann'] }
        it('moves the label link') { expect(plan.moves).to eq moves }
        it('names nothing') { expect(plan.notes).to eq [] }
      end

      context 'when the dom has neither label nor path' do
        before do
          folder_has('ann')
          entry('ann', '/code')
        end

        let(:plan) { sut({ 'ann' => {} }).plan }

        it('leaves the row') { expect(plan.leaving).to eq ['ann'] }
        it('moves nothing') { expect(plan.moves).to eq [] }
        it('names nothing') { expect(plan.notes).to eq [] }
      end

      context 'with bob who stays in the dom of ann' do
        let(:rows) do
          gone.merge('bob' => { 'home' => '/h/bob', 'dom' => 'ann' })
        end
        let(:notes) { ['ann', 'ann  🐶'].map { "#{at(_1)} (its dudes stay)" } }

        before { made_links }

        let(:plan) { sut(made, rows, []).plan.to_a }

        it('keeps dom and names links') { expect(plan).to eq([[], [], notes]) }
      end

      context 'when the dom stays and its links are gone' do
        let(:rows) do
          gone.merge('bob' => { 'home' => '/h/bob', 'dom' => 'ann' })
        end

        before do
          folder_has
          absent('ann')
          absent('ann  🐶')
        end

        it('keeps the row') do
          expect(sut(made, rows, []).plan.leaving).to eq []
        end
      end

      context 'with other links in the folder' do
        let(:rows) do
          gone.merge('bob' => { 'home' => '/h/bob', 'dom' => 'ann' })
        end

        before do
          folder_has('ann', 'ann  🐶', 'bob', 'team')
          entry('ann', '/code')
          entry('ann  🐶', 'ann')
          entry('bob', '/h/bob')
          entry('team', '/elsewhere')
          dont_allow(Uninstall::Mover).move
        end

        it('keeps each link') { sut(made, rows).move(sut(made, rows).plan) }
      end

      context 'with a link whose text is not the row path' do
        let(:notes) { ["#{at('ann')} (not made by dude)"] }
        let(:moves) { [['ann  🐶', 'ann']] }

        before do
          folder_has('ann', 'ann  🐶')
          entry('ann', '/elsewhere')
          entry('ann  🐶', 'ann')
        end

        let(:plan) { sut.plan }

        it('keeps it and names it') do
          expect(plan.to_a).to eq([[], moves, notes])
        end
      end

      context 'with a link whose text is not the dom name' do
        before do
          folder_has('ann', 'ann  🐶')
          entry('ann', '/code')
          entry('ann  🐶', 'other')
        end

        let(:plan) { sut.plan }

        let(:notes) { ["#{at('ann  🐶')} (not made by dude)"] }

        it('names the link') { expect(plan.notes).to eq notes }
        it('leaves the row') { expect(plan.leaving).to eq [] }
      end

      context 'with a dom link that is a folder' do
        before do
          folder_has('ann')
          plain('ann')
          absent('ann  🐶')
        end

        let(:notes) { ["#{at('ann')} (not made by dude)"] }

        it('names the folder') { expect(sut.plan.notes).to eq notes }
      end

      context 'when a link is dangling' do
        let(:moves) { [['ann', 'ann']] }

        before do
          folder_has('ann')
          stub(Files).exist?(at('ann')) { false }
          stub(Files).symlink?(at('ann')) { true }
          stub(Files).readlink(at('ann')) { '/code' }
          absent('ann  🐶')
        end

        it('moves the dangling link') { expect(sut.plan.moves).to eq moves }
      end

      context 'when no link can move' do
        let(:notes) { ['ann', 'ann  🐶'].map { "#{at(_1)} (cannot move)" } }

        before do
          made_links
          stub_moves('ann', 'ann  🐶', ok: false)
          stub(Files).empty?(dom) { true }
          dont_allow(Files).rmdir
        end

        let(:result) { sut.move(sut.plan) }

        it('names each link') { expect(result.first).to eq notes }
        it('keeps the dom row') { expect(result.last).to eq %w[ann ann] }
        it('keeps the empty dom folder') { sut.move(sut.plan) }
      end

      context 'with a fork of a dom' do
        let(:doms) { made.merge(fork => fork_row) }

        before do
          folder_has('ann', 'ann  🐶', fork)
          entry('ann', '/code')
          entry('ann  🐶', 'ann')
          entry(fork, 'ann')
        end

        let(:plan) { sut(doms).plan }
        let(:leaving) { ['ann', fork] }
        let(:parent_moves) { [['ann', 'ann'], ['ann  🐶', 'ann']] }

        it('leaves the parent and the fork') do
          expect(plan.leaving).to eq leaving
        end
        it('moves the parents') do
          expect(plan.moves.first(2)).to eq parent_moves
        end
        it('moves the fork link') { expect(plan.moves.last).to eq [fork, fork] }
        it('names nothing') { expect(plan.notes).to eq [] }

        context 'when a dude of the fork stays' do
          let(:rows) do
            gone.merge('bob' => { 'home' => '/h/bob', 'dom' => fork })
          end
          let(:plan) { sut(doms, rows).plan }

          it('leaves nothing') { expect(plan.leaving).to eq [] }
          it('moves nothing') { expect(plan.moves).to eq [] }
        end

        context 'when a dude of the parent stays' do
          let(:rows) do
            gone.merge('bob' => { 'home' => '/h/bob', 'dom' => 'ann' })
          end
          let(:plan) { sut(doms, rows).plan }
          let(:kept_notes) { [kept('ann'), kept('ann  🐶'), kept(fork)] }

          def kept(name) = "#{at(name)} (its dudes stay)"

          it('names the kept links') { expect(plan.notes).to eq kept_notes }
          it('moves nothing') { expect(plan.moves).to eq [] }
        end

        context 'when the fork moves' do
          before do
            stub_moves('ann', 'ann  🐶')
            stub(Files).empty?(dom) { true }
            mock(Uninstall::Mover)
              .move(at(fork), File.join(folder, 'dom', fork)) { true }
            mock(Files).rmdir(dom)
          end

          it('moves the fork, then the dom') { sut(doms).move(sut(doms).plan) }
        end
      end

      context 'with a fork whose parent row is gone' do
        let(:doms) { { fork => fork_row } }
        let(:plan) { sut(doms).plan }
        let(:notes) { ["#{at('ann')} (points to a gone dude home)"] }

        before do
          folder_has('ann', fork)
          entry('ann', '/h/ann')
          entry(fork, 'ann')
        end

        it('names the parent link as gone') { expect(plan.notes).to eq notes }
        it('leaves a fork with no parent row') do
          expect(plan.leaving).to eq [fork]
        end
      end

      context 'with a dom link to a gone home' do
        let(:notes) { ["#{at('ann')} (not made by dude)"] }

        before do
          folder_has('ann', 'ann  🐶')
          entry('ann', '/h/ann')
          entry('ann  🐶', 'ann')
        end

        it('names the link once') { expect(sut.plan.notes).to eq notes }
      end

      context 'with a link to a dude home' do
        let(:rows) { gone }
        let(:notes) { swept(sut(made, rows)) }
        let(:went) { ["#{at('bob')} (points to a gone dude home)"] }
        let(:stays) { ["#{at('bob')} (its dude stays)"] }

        def swept(run) = run.plan.tap { run.move(_1) }.notes

        before do
          folder_has('bob')
          absent('ann')
          absent('ann  🐶')
          dont_allow(Uninstall::Mover).move
          dont_allow(Files).rmdir
        end

        context 'when its dude went' do
          before { entry('bob', '/h/ann') }

          it('names it as gone') { expect(notes).to eq(went) }
        end

        context 'when a gone row has no home' do
          let(:gone) { { 'ann' => {} } }

          before { entry('bob', '.') }

          it('names nothing') { expect(notes).to eq [] }
        end

        context 'when its dude stays' do
          let(:rows) { gone.merge('bob' => { 'home' => '/h/bob' }) }

          before { entry('bob', '/h/bob') }

          it('names it as staying') { expect(notes).to eq(stays) }

          context 'when a gone row has the same home' do
            let(:gone) { { 'ann' => { 'home' => '/h/bob' } } }

            it('names it as stayed') { expect(notes).to eq(stays) }
          end
        end

        context 'with a home that has moved' do
          let(:gone) { { 'ann' => { 'home' => '/roster/ann' } } }

          context 'with a relative link' do
            before { entry('bob', '../ann') }

            it('names a relative link as gone') { expect(notes).to eq(went) }
          end

          context 'with a link through another link' do
            before do
              entry('alias', '..')
              entry('bob', "#{at('alias')}/ann")
              stub(Files).real(at('alias')) { '/roster' }
            end

            it('names a link through a link as gone') do
              expect(notes).to eq(went)
            end
          end
        end

        context 'with a home that the roster has through a link' do
          let(:gone) { { 'ann' => { 'home' => '/roster/alias' } } }

          before do
            stub(Files).real('/roster/alias') { '/roster' }
            entry('bob', '/roster')
          end

          it('names the real path as gone') { expect(notes).to eq(went) }

          context 'when its dude stays' do
            let(:rows) { { 'bob' => { 'home' => '/roster/alias' } } }

            it('names the real path as staying') { expect(notes).to eq(stays) }
          end
        end
      end

      context 'with a link to anything else' do
        before do
          folder_has('mine')
          entry('mine', '/elsewhere')
          absent('ann')
          absent('ann  🐶')
          dont_allow(Uninstall::Mover).move
        end

        it('names nothing') { expect(sut.plan.notes).to eq [] }
        it('keeps the link') { sut.move(sut.plan) }
      end

      context 'with a plain file in the dom' do
        before do
          folder_has('mine')
          plain('mine')
          absent('ann')
          absent('ann  🐶')
          dont_allow(Files).readlink
        end

        it('names nothing') { expect(sut.plan.notes).to eq [] }
      end

      context 'with a relative link in the dom' do
        let(:gone) { { 'ann' => { 'home' => '/roster/folder/ann' } } }

        before do
          folder_has('bob')
          entry('bob', 'ann')
          absent('ann')
          absent('ann  🐶')
        end

        let(:plan) { sut.plan }

        it('reads it from the dom, not the folder') do
          expect(plan.notes).to eq []
        end
      end

      context 'with a link whose home is missing' do
        let(:rows) { { 'ann' => { 'home' => '/nowhere-else' } } }

        before do
          folder_has('ghost')
          entry('ghost', '/nowhere')
          absent('ann')
          absent('ann  🐶')
        end

        it('names nothing') { expect(sut(made, rows).plan.notes).to eq [] }
      end

      context 'with a dom folder that it cannot read' do
        before do
          stub(Files).directory?(dom) { true }
          stub(Files).readable?(dom) { false }
        end

        let(:plan) { sut.plan.to_a }
        let(:notes) { unread }

        it('keeps each dom and names the folder') { expect(plan).to eq notes }
      end

      context 'with a dom folder that it cannot enter' do
        before do
          stub(Files).directory?(dom) { true }
          stub(Files).readable?(dom) { true }
          stub(Files).executable?(dom) { false }
        end

        let(:plan) { sut.plan.to_a }
        let(:notes) { unread }

        it('keeps the doms and names the folder') { expect(plan).to eq notes }
      end

      context 'when there is no dom folder' do
        before do
          stub(Files).directory?(dom) { false }
          absent('ann')
          absent('ann  🐶')
          dont_allow(Files).children
        end

        let(:plan) { sut.plan }

        it('names nothing') { expect(plan.notes).to eq [] }
        it('moves nothing') { expect(plan.moves).to eq [] }
      end
    end
  end
end
