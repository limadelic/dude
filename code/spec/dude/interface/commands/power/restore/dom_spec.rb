require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/commands/power/restore'
require_relative '../../../../../examples/restore_stubs'

module Dude
  module Interface
    module Commands
      module Power
        describe Restore do
          include_context 'restore with stubs'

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

          def quiet
            sut.call
          rescue SystemExit
            nil
          end

          describe '#call' do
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

                it('exits 1') { exits_one }
              end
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
          end
        end
      end
    end
  end
end
