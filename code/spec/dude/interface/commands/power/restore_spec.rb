require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/power/restore'

module Dude
  module Interface
    module Commands
      module Power
        describe Restore do
          let(:sut) do
            described_class.new(words, registry, off: off, known: known)
          end
          let(:words) { %w[dom plum] }
          let(:registry) { Object.new }
          let(:off) { Object.new }
          let(:retired) { Object.new }
          let(:writer) { Object.new }
          let(:dom) { Object.new }
          let(:pending) { Object.new }
          let(:relaunch) { Object.new }
          let(:targets) { [['otter', 'o1', '/fixture/plum']] }
          let(:results) { [['otter', :ok, nil]] }
          let(:back) { Object.new }
          let(:known) { Object.new }

          before do
            stub(Dudes::Moves::Trash::Back).new(anything, registry) { back }
            stub(back).call { false }
            stub(back).refused? { false }
            stub(Env).session { 'g1' }
            stub(Pending).new(words, retired, 'g1') { pending }
            stub(pending).call { targets }
            stub(Dudes::Moves::Trash::Back).sessioned?(anything) { true }
            stub(Dudes::Roster).new { writer }
            stub(registry).removed { [] }
            stub(registry).removed_rows { {} }
            stub(registry).roster { {} }
            stub(known).live { [] }
            stub(off).show { false }
          end

          def mock_unmarks
            targets.each do |name, _id, _folder|
              mock(writer).restore('dudes', name).ordered
            end
            mock(Dudes::Sleep::Relaunch).new(targets) { relaunch }.ordered
            stub(relaunch).call { results }
          end

          def refuse_one
            stub(back).refused? { true }
            stub(registry).retired { retired }
            dont_allow(Dudes::Moves::Aside).takeover
            dont_allow(Dudes::Sleep::Relaunch).new
            refuse(*targets)
          end

          def refuse(*dudes)
            dudes.each do |name, id, _folder|
              stub(Dudes::Moves::Trash::Back).sessioned?(id) { false }
              dont_allow(writer).restore('dudes', name)
            end
          end

          def dom_trash(given)
            trash = Object.new
            stub(Dudes::Moves::Trash::Dom).new('plum', registry) { trash }
            stub(trash).call { given }
            stub(registry).retired { retired }
            stub(Dudes::Dom::Retirement).new('plum', retired) { dom }
          end

          def mixed_dom
            dom_trash([])
            stub(Dudes::Moves::Aside).takeover(registry, words)
            stub(dom).restore
            refuse(targets[1])
          end

          def mixed_back
            mock(writer).restore('dudes', 'otter')
            mock(writer).restore('dudes', 'heron')
            relaunch_on([targets[0], targets[2]], results)
          end

          def relaunch_on(list, results)
            mock(Dudes::Sleep::Relaunch).new(list) { relaunch }
            stub(relaunch).call { results }
          end

          def prints(*lines)
            lines.each { |line| mock(Terminal).puts(line).ordered }
          end

          def refusals(*names)
            names.each do |name|
              line = "#{name} has no session to bring back"
              mock(Terminal).puts(line).ordered
            end
          end

          def exits_one
            expect { sut.call }.to raise_error(having_attributes(status: 1))
          end

          def quiet
            sut.call
          rescue SystemExit
            nil
          end

          describe '#call' do
            context 'when the name is a live dude' do
              let(:words) { %w[otter -rm] }

              before do
                stub(known).live { ['otter'] }
              end

              before { mock(Terminal).puts('otter is on already') }

              it('says it is on already') { sut.call }
            end

            context 'when the words name a dom' do
              before do
                mock(Dudes::Moves::Aside).takeover(registry, words)
                mock(registry).retired { retired }.ordered
                mock(Dudes::Dom::Retirement)
                  .new('plum', retired) { dom }.ordered
                mock(dom).restore.ordered
                mock_unmarks
              end

              context 'when a dude is back in the dom' do
                before { mock(Terminal).puts('back: otter') }

                it('unmarks the dude and prints its line') { sut.call }
              end

              context 'when a dude of the dom comes back from the trash' do
                let(:trash_dom) { Object.new }

                before do
                  stub(Dudes::Moves::Trash::Dom).new('plum', registry) do
                    trash_dom
                  end
                  stub(trash_dom).call { ['plum.fern'] }
                  mock(writer).restore('dudes', 'plum.fern')
                  mock(Terminal).puts('back: otter')
                end

                it('unmarks the trashed dude too') { sut.call }
              end

              context 'when no dude is retired in the dom' do
                let(:targets) { [] }
                let(:results) { [] }

                before { dont_allow(Terminal).puts }

                it('restores the dom and prints nothing') { sut.call }
              end

              context 'when one dude fails and one is back' do
                let(:gull) { ['gull', 'g1', '/fixture/plum'] }
                let(:targets) { [['otter', 'o1', '/fixture/plum'], gull] }
                let(:results) do
                  [['otter', :failed, 'otter: boom'], ['gull', :ok, nil]]
                end

                before do
                  mock(Terminal).puts('otter: boom').ordered
                  mock(Terminal).puts('back: gull').ordered
                end

                it('prints both lines') { quiet }

                let(:exit_one) { having_attributes(status: 1) }

                it('exits 1') { expect { sut.call }.to raise_error(exit_one) }
              end
            end

            context 'when an off dude has a removed row with no session' do
              let(:words) { %w[pip -rm] }

              before do
                stub(back).refused? { true }
                stub(registry).roster { { 'pip' => {} } }
                dont_allow(Dudes::Moves::Aside).takeover
                prints('pip is off')
              end

              it('prints it is off and exits 1') { exits_one }
            end

            context 'when the dude has no session to bring back' do
              let(:words) { %w[otter -rm] }

              before do
                refuse_one
                refusals('otter')
              end

              it('prints its line and exits 1') { exits_one }
            end

            context 'when a live dude has the same name and no session' do
              let(:words) { %w[otter -rm] }

              before do
                stub(known).live { ['otter'] }
                refuse_one
                mock(Terminal).puts('otter is on already')
              end

              it('says it is on already') { sut.call }
            end

            context 'when the dude has no session id' do
              let(:words) { %w[otter -rm] }
              let(:targets) { [['otter', nil, '/fixture/plum']] }

              before do
                refuse_one
                prints('otter has no session')
              end

              it('prints the short line and exits 1') { exits_one }
            end

            context 'when every dude of the dom has no session' do
              let(:targets) do
                [
                  ['otter', 'o1', '/fixture/plum'],
                  ['gull', 'g1', '/fixture/plum']
                ]
              end

              before do
                dom_trash([])
                stub(Dudes::Moves::Aside).takeover(registry, words)
                refuse(*targets)
              end

              before do
                dont_allow(dom).restore
                dont_allow(Dudes::Sleep::Relaunch).new
                refusals('otter', 'gull')
              end

              it('keeps the dom removed and exits 1') { exits_one }
            end

            context 'when a dude of the dom has no session' do
              let(:targets) do
                [
                  ['otter', 'o1', '/fixture/plum'],
                  ['gull', 'g1', '/fixture/plum']
                ]
              end

              before do
                dom_trash(['otter'])
                stub(Dudes::Moves::Aside).takeover(registry, words)
                stub(dom).restore
                refuse(targets.last)
                mock(writer).restore('dudes', 'otter').twice
              end

              before do
                relaunch_on([targets.first], [['otter', :ok, nil]])
                prints('back: otter', 'gull has no session to bring back')
              end

              it('relaunches only the good one and exits 1') { exits_one }
            end

            context 'when a dom has good, refused and good dudes' do
              let(:targets) do
                [
                  ['otter', 'o1', '/fixture/plum'],
                  ['gull', 'g1', '/fixture/plum'],
                  ['heron', 'h2', '/fixture/plum']
                ]
              end
              let(:results) { [['otter', :ok, nil], ['heron', :ok, nil]] }
              let(:lines) do
                [
                  'back: otter',
                  'gull has no session to bring back',
                  'back: heron'
                ]
              end

              before do
                mixed_dom
                mixed_back
                prints(*lines)
              end

              it('prints the lines in the order of the dom') { exits_one }
            end

            context 'when the word is a dude' do
              let(:words) { %w[otter] }

              before do
                mock(Dudes::Moves::Aside).takeover(registry, words)
                mock(registry).retired { retired }.ordered
                dont_allow(Dudes::Dom::Retirement).new
                mock_unmarks
                mock(Terminal).puts('back: otter')
              end

              it('restores the dude only and prints its line') { sut.call }
            end

            context 'when the on word is in the words' do
              let(:words) { %w[otter on] }

              before do
                stub(back).call { true }
                stub(registry).retired { retired }
                dont_allow(Dudes::Moves::Aside).takeover
                mock(Dudes::Moves::Trash::Back).new('otter', registry) { back }
                mock_unmarks
                mock(Terminal).puts('back: otter')
              end

              it('looks up the dude without the on word') { sut.call }
            end

            context 'when the dude is back from the trash' do
              let(:words) { %w[otter] }

              before do
                stub(back).call { true }
                stub(registry).retired { retired }
                dont_allow(Dudes::Moves::Aside).takeover
                mock_unmarks
                mock(Terminal).puts('back: otter')
              end

              it('restores it and skips the takeover') { sut.call }
            end

            context 'when the name is an off dude' do
              let(:words) { %w[Maple attic] }

              before do
                stub(registry).retired { retired }
                stub(off).show('Maple attic') { true }
                mock(Terminal).puts('back: Maple attic')
              end

              it('prints its back line') { sut.call }
            end

            context 'when the name is struck and also off' do
              let(:words) { %w[dude] }

              before do
                stub(off).show('dude') { true }
                dont_allow(Dudes::Moves::Aside).takeover
                dont_allow(Dudes::Sleep::Relaunch).new
                mock(Terminal).puts('back: dude')
              end

              it('brings the off session back only') { sut.call }
            end
          end
        end
      end
    end
  end
end
