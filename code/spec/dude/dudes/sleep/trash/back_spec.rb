require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/sleep/trash/back'

module Dude
  module Dudes
    module Sleep
      describe Trash::Back do
        let(:sut) do
          described_class.new(
            'otter', registry, kit: kit, roster: roster, parked: parked,
            rows: rows
          )
        end
        let(:registry) { Object.new }
        let(:kit) { Object.new }
        let(:roster) { Object.new }
        let(:parked) { Object.new }
        let(:rows) { Object.new }
        let(:check) { Object.new }
        let(:home) { '/p/.claude/dudes/otter' }
        let(:roster_row) { { 'id' => 'o1', 'home' => home } }
        let(:off_row) { { 'id' => 'o1', 'cwd' => '/p' } }
        let(:row) { { 'name' => 'otter', 'roster' => roster_row } }
        let(:came) { roster_row.merge('removed' => true) }
        let(:named) { came.merge('was' => 'otter') }
        let(:dude_row) { row.merge('name' => 'dude') }

        before do
          stub(Birth::NameTaken).new('otter', registry, []) { check }
          stub(check).call { false }
          stub(registry).removed { [] }
          stub(kit).live { [] }
          stub(rows).newest('otter') { '/tmp/d/rm/o1' }
          stub(Files).json('/tmp/d/rm/o1/row.json') { row }
          stub(Files).exist?('/tmp/d/rm/o1/home') { false }
          stub(Files).mktmpdir { '/tmp/t' }
          stub(Files).mv('/tmp/d/rm/o1', '/tmp/t')
        end

        describe '#call' do
          context 'when no trash row has the name' do
            before do
              stub(rows).newest('otter') { nil }
              dont_allow(roster).add
            end

            it('gives nothing back') { expect(sut.call).to be false }
          end

          context 'when the name is free and the home stays' do
            before do
              mock(roster).add('dudes', 'otter', came)
            end

            it('gives the dude back under its name') do
              expect(sut.call).to be true
            end
          end

          context 'when dude is live and dude1 is in off.json' do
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
              stub(Moves::Aside).free_name('otter', registry, [], kit, home) do
                'otter1'
              end
              mock(roster).add('dudes', 'otter1', named)
            end

            it('gives the dude back under the free number') { sut.call }
          end

          context 'when the home was moved and its place is taken' do
            let(:to) { '/p/.claude/dudes/otter1' }
            let(:moved) { named.merge('home' => to) }

            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(check).call { true }
              stub(Moves::Aside).free_name('otter', registry, [], kit, home) do
                'otter1'
              end
              stub(Files).mkdir_p('/p/.claude/dudes')
              mock(Files).mv('/tmp/d/rm/o1/home', to)
              mock(roster).add('dudes', 'otter1', moved)
            end

            it('moves the home to the numbered place') { sut.call }
          end

          context 'when the name is free and its folder is there' do
            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(Moves::Aside).free_name('otter', registry, [], kit, home) do
                'otter1'
              end
              stub(Files).mkdir_p('/p/.claude/dudes')
              mock(Files).mv('/tmp/d/rm/o1/home', '/p/.claude/dudes/otter1')
              mock(roster).add('dudes', 'otter1', named.merge('home' => to))
            end

            let(:to) { '/p/.claude/dudes/otter1' }

            it('moves the home to a free number') { sut.call }
          end

          context 'when a number is a folder with no row' do
            let(:two) { named.merge('home' => '/p/.claude/dudes/otter2') }

            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(Files).exist?('/p/.claude/dudes/otter1') { true }
              stub(Files).exist?('/p/.claude/dudes/otter2') { false }
              stub(check).call { true }
              stub(kit).taken? { false }
              stub(registry).removed_rows { {} }
              stub(Files).mkdir_p('/p/.claude/dudes')
              mock(Files).mv('/tmp/d/rm/o1/home', '/p/.claude/dudes/otter2')
              mock(roster).add('dudes', 'otter2', two)
            end

            it('moves the home to the number with no folder') { sut.call }
          end

          context 'when the row has an off session' do
            let(:row) do
              { 'name' => 'otter', 'roster' => roster_row, 'off' => off_row }
            end

            before do
              stub(roster).add
              mock(parked).put('otter', off_row)
            end

            it('puts the off row under the name') { sut.call }
          end
        end
      end
    end
  end
end
