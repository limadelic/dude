require_relative '../../../../../spec_helper'
require_relative '../../../../../../lib/dude/dudes/moves/trash/back'
require_relative '../../../../../../lib/dude/dudes/moves/trash/fork/notes'
require_relative '../../../../../../lib/dude/dudes/home'
require_relative '../../../../../../lib/dude/claude/transcript/record'
require_relative '../../../../../examples/back_stubs'

module Dude
  module Dudes
    module Moves
      describe Trash::Back do
        include_context 'with a dude in the trash'

        let(:dude_row) { row.merge('name' => 'dude') }

        describe '#call' do
          context 'when the name is free and the home stays' do
            before do
              mock(roster).add('dudes', 'otter', came)
              mock(files).back
            end

            it('gives the dude back under its name') do
              expect(sut.call).to be true
            end
          end

          context 'when a migo of the dude is gone' do
            let(:roster_row) do
              { 'id' => 'o1', 'home' => home, 'migos' => %w[kite] }
            end

            before do
              mock(roster).add('dudes', 'otter', came.except('migos'))
              mock(files).back
            end

            it('comes back with no gone migo') { expect(sut.call).to be true }
          end

          context 'when dude is live and dude1 is taken' do
            let(:sut) do
              described_class.new(
                'dude', registry, kit: kit, roster: roster, parked: parked,
                rows: rows
              )
            end

            before do
              stub(Birth::NameTaken).new('dude', registry, []) { check }
              stub(rows).newest('dude') { '/tmp/d/rm/o1' }
              stub(Files).json('/tmp/d/rm/o1/row.json') { dude_row }
              stub(check).call { true }
              stub(kit).taken?('dude1', []) { true }
              stub(kit).taken?('dude2', []) { false }
              stub(Files).exist?('/p/.claude/dudes/dude2') { false }
              stub(registry).removed { [] }
              stub(registry).removed_rows { {} }
              mock(roster).add('dudes', 'dude2', came.merge('was' => 'dude'))
              dont_allow(files).back
            end

            it('gives the trashed dude back as dude2') { sut.call }
          end

          context 'when the live session is the dude itself' do
            before do
              stub(kit).live { [{ 'name' => 'otter', 'sessionId' => 'o1' }] }
              mock(roster).add('dudes', 'otter', came)
            end

            it('gives the dude back under its own name') { sut.call }
          end

          context 'when the name is taken by a new dude' do
            before do
              stub(check).call { true }
              stub(Aside).free_name('otter', registry, [], kit, home) do
                'otter1'
              end
              mock(roster).add('dudes', 'otter1', named)
              dont_allow(files).back
            end

            it('gives the dude back under the free number') { sut.call }
          end
        end
      end
    end
  end
end
