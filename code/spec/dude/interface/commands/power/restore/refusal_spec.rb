require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/interface/commands/power/restore'
require_relative '../../../../../examples/restore_stubs'

module Dude
  module Interface
    module Commands
      module Power
        describe Restore do
          include_context 'restore with stubs'

          def refuse_one
            stub(back).refused? { true }
            stub(registry).retired { retired }
            dont_allow(Dudes::Moves::Aside).takeover
            dont_allow(Dudes::Sleep::Relaunch).new
            refuse(*targets)
          end

          def refusals(*names)
            names.each do |name|
              line = "#{name} has no session to bring back"
              mock(Terminal).puts(line).ordered
            end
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
          end
        end
      end
    end
  end
end
