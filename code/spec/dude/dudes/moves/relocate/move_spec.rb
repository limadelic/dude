require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/move'

module Dude
  module Dudes
    module Moves
      module Relocate
        describe Move do
          let(:old) { '/fig/.claude/silos/otter' }
          let(:new) { '/plum/.claude/dudes/otter' }
          let(:homes) { { old => new } }
          let(:group) { ['otter', 'otter ⑂ dew'] }
          let(:same) { group.to_h { [_1, _1] } }
          let(:rows) do
            {
              'otter' => { 'id' => 'one', 'home' => old },
              'otter ⑂ dew' => {
                'id' => 'two', 'home' => old, 'parent' => 'otter'
              }
            }
          end
          let(:doms) { { 'plum' => { 'path' => '/plum' } } }
          let(:registry) { Object.new }
          let(:merger_class) { Object.new }
          let(:merger) { Object.new }
          let(:sessions) { Object.new }
          let(:session) { Object.new }
          let(:parked) { Object.new }
          let(:roster) { Object.new }
          let(:move) do
            described_class.new(
              'otter', 'plum', registry,
              merge: merger_class, parked:, roster:, rename: sessions
            )
          end

          def session_call(id, name)
            mock(sessions).new(id, name, homes, {}, lines: false) { session }
          end

          def stub_merge
            stub(merger_class).new(old, new) { merger }
            stub(merger).call
          end

          def stub_parked = stub(parked).rename(same, homes, {})

          def stub_roster = stub(roster).rehome('dudes', group, new)

          def stub_session(id, name)
            stub(sessions).new(id, name, homes, {}, lines: false) { session }
          end

          def stub_renames
            stub_session('one', 'otter')
            stub_session('two', 'otter ⑂ dew')
            stub(session).call
          end

          before do
            stub(registry).roster { rows }
            stub(registry).doms { doms }
          end

          context 'a live dude with a home outside its dom' do
            before do
              mock(merger_class).new(old, new) { merger }
              mock(merger).call
              stub_parked
              stub_roster
              stub_renames
            end

            it('merges the old home into the new one') { move.call }
          end

          context 'a live dude with a home outside its dom, parked rows' do
            before do
              mock(parked).rename(same, homes, {})
              stub_merge
              stub_roster
              stub_renames
            end

            it('points the parked rows of the group to the new home') do
              move.call
            end
          end

          context 'a live dude with a home outside its dom, roster' do
            before do
              mock(roster).rehome('dudes', group, new)
              stub_merge
              stub_parked
              stub_renames
            end

            it('rehomes the group in the roster') { move.call }
          end

          context 'a live dude with a home outside its dom, sessions' do
            before do
              session_call('one', 'otter')
              session_call('two', 'otter ⑂ dew')
              mock(session).call.twice
              stub_merge
              stub_parked
              stub_roster
            end

            it('renames each session of the group without its lines') do
              move.call
            end
          end

          context 'a home that shares the text of the dom path' do
            let(:old) { '/plumtree/.claude/silos/otter' }

            before do
              mock(merger_class).new(old, new) { merger }
              mock(merger).call
              stub_parked
              stub_roster
              stub_renames
            end

            it('moves a home that only shares the text of the dom') do
              move.call
            end
          end

          context 'a roster dude outside the group with another home' do
            let(:rows) do
              super().merge(
                'fig' => { 'id' => 'three', 'home' => '/fig/silos' }
              )
            end

            before do
              mock(merger_class).new(old, new) { merger }
              mock(merger).call
              mock(parked).rename(same, homes, {})
              mock(roster).rehome('dudes', group, new)
              session_call('one', 'otter')
              session_call('two', 'otter ⑂ dew')
              mock(session).call.twice
              dont_allow(sessions).new('three', 'fig', homes, {}, lines: false)
            end

            it('moves the group and leaves a dude on another home') do
              move.call
            end
          end

          context 'a fork row with no id' do
            let(:rows) do
              super().merge(
                'otter ⑂ fog' => { 'home' => old, 'parent' => 'otter' }
              )
            end
            let(:group) { ['otter', 'otter ⑂ dew', 'otter ⑂ fog'] }

            before do
              stub_merge
              stub_parked
              stub_roster
              stub_renames
              session_call(nil, 'otter ⑂ fog')
            end

            it('renames the fork with no id') { move.call }
          end

          context 'the merge raises' do
            before do
              stub(merger_class).new(old, new) { merger }
              mock(merger).call { raise Files::Refused }
              dont_allow(parked).rename
              dont_allow(roster).rehome
            end

            it('leaves the rows') do
              expect { move.call }.to raise_error(Files::Refused)
            end
          end

          context 'a fork row' do
            let(:rows) do
              { 'otter' => { 'id' => 'one', 'home' => old, 'fork' => 'dew' } }
            end

            before { dont_allow(merger_class).new }

            it('does not move a fork') { move.call }
          end

          context 'a dom on the home' do
            let(:doms) { { 'plum' => { 'path' => '/home/walter' } } }
            let(:new) { '/home/walter/.claude/dudes/otter' }

            before { stub(Env).home { '/home/walter' } }

            context 'a home in the claude folder' do
              let(:old) { '/home/walter/.claude/silos/otter' }

              before { dont_allow(merger_class).new }

              it('does not move a home in the claude folder') { move.call }
            end

            context 'a home in another folder of the home' do
              let(:old) { '/home/walter/plum/.claude/dudes/otter' }

              before do
                mock(merger_class).new(old, new) { merger }
                mock(merger).call
                stub_parked
                stub_roster
                stub_renames
              end

              it('moves a home in another folder') { move.call }
            end
          end

          context 'a home already in its dom' do
            let(:old) { '/plum/.claude/silos/otter' }

            before { dont_allow(merger_class).new }

            it('does not move a dude that is home') { move.call }
          end

          context 'a home shared with a dude outside the group' do
            let(:rows) do
              super().merge('fig' => { 'id' => 'three', 'home' => old })
            end

            before { dont_allow(merger_class).new }

            it('does not move a home that another dude keeps') { move.call }
          end

          context 'a dude not in the roster' do
            let(:rows) { {} }

            before { dont_allow(merger_class).new }

            it('does not move a dude that is not in the roster') { move.call }
          end

          context 'a row with no home' do
            let(:rows) { { 'otter' => { 'id' => 'one' } } }

            before { dont_allow(merger_class).new }

            it('does not move a row with no home') { move.call }
          end

          context 'a row with no home and no dom' do
            let(:rows) { { 'otter' => { 'id' => 'one' } } }
            let(:move) do
              described_class.new(
                'otter', nil, registry,
                merge: merger_class, parked:, roster:, rename: sessions
              )
            end

            before { dont_allow(merger_class).new }

            it('moves nothing') { move.call }
          end

          context 'the default merge' do
            let(:move) { build(parked:, roster:, rename: sessions) }

            before do
              mock(Merge).new(old, new) { merger }
              stub(merger).call
              stub_parked
              stub_roster
              stub_renames
            end

            it('merges with the real merge') { move.call }
          end

          context 'the default parked rows' do
            let(:move) { build(merge: merger_class, roster:, rename: sessions) }

            before { mock(Sleep::Parked).new { parked } }

            it('takes the parked rows from the real parked class') { move }
          end

          context 'the default roster' do
            let(:move) { build(merge: merger_class, parked:, rename: sessions) }

            before { mock(Roster).new { roster } }

            it('takes the roster from the real roster class') { move }
          end

          context 'the default rename' do
            let(:move) { build(merge: merger_class, parked:, roster:) }

            before do
              stub_merge
              stub_parked
              stub_roster
              mock(SessionRename)
                .new('one', 'otter', homes, {}, lines: false) { session }
              mock(SessionRename)
                .new('two', 'otter ⑂ dew', homes, {}, lines: false) { session }
              stub(session).call
            end

            it('renames the sessions with the real session rename') do
              move.call
            end
          end

          def build(**given)
            described_class.new('otter', 'plum', registry, **given)
          end
        end
      end
    end
  end
end
