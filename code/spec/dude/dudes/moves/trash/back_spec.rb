require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/trash/back'
require_relative '../../../../../lib/dude/dudes/moves/trash/fork/notes'
require_relative '../../../../../lib/dude/dudes/home'
require_relative '../../../../../lib/dude/claude/transcript/record'

module Dude
  module Dudes
    module Moves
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
        let(:transcript) { Object.new }
        let(:exists) { true }
        let(:files) { Object.new }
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
          stub(registry).roster { {} }
          stub(rows).newest('otter') { '/tmp/d/rm/o1' }
          stub(Files).json('/tmp/d/rm/o1/row.json') { row }
          stub(Files).exist?('/tmp/d/rm/o1/home') { false }
          stub(Files).mktmpdir { '/tmp/t' }
          stub(Files).mv('/tmp/d/rm/o1', '/tmp/t')
          stub(Claude::Transcript::Record).new('o1') { transcript }
          stub(transcript).exist? { exists }
          stub(Trash::Fork::Notes).new { files }
          stub(files).back
          stub(Trash::Merge).new { merge }
          stub(merge).call
        end

        let(:merge) { Object.new }

        describe '#refused?' do
          context 'when the trashed session has no transcript' do
            let(:exists) { false }

            it('is refused') { expect(sut.refused?).to be true }
          end

          context 'when the trashed session has a transcript' do
            it('is not refused') { expect(sut.refused?).to be false }
          end

          context 'when no trash row has the name' do
            before { stub(rows).newest('otter') { nil } }

            it('is not refused') { expect(sut.refused?).to be false }
          end
        end

        describe '#call' do
          context 'when no trash row has the name' do
            before do
              stub(rows).newest('otter') { nil }
              dont_allow(roster).add
            end

            it('gives nothing back') { expect(sut.call).to be false }
          end

          context 'when the session has no transcript' do
            let(:exists) { false }

            before do
              dont_allow(roster).add
              dont_allow(parked).put
              dont_allow(Files).mv('/tmp/d/rm/o1', '/tmp/t')
            end

            it('refuses before it gives or moves anything') do
              expect(sut.call).to be false
            end
          end

          context 'when the row has no session id' do
            let(:roster_row) { { 'home' => home } }

            before do
              dont_allow(roster).add
              dont_allow(Files).mv('/tmp/d/rm/o1', '/tmp/t')
            end

            it('refuses before it gives or moves anything') do
              expect(sut.call).to be false
            end
          end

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

            it('gives the dude back with no gone migo') do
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

          context 'when the home was moved and its place is taken' do
            let(:to) { '/p/.claude/dudes/otter1' }
            let(:moved) { named.merge('home' => to) }

            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(check).call { true }
              stub(Aside).free_name('otter', registry, [], kit, home) do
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
              stub(Files).entries(home) { ['CLAUDE.md'] }
              stub(Aside).free_name('otter', registry, [], kit, home) do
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

          context 'when the home moved and the off row has flags' do
            let(:to) { '/p/.claude/dudes/otter1' }
            let(:settings) { %({"hooks":"dude home_file #{home}/CLAUDE.md"}) }
            let(:new_settings) do
              %({"hooks":"dude home_file #{to}/CLAUDE.md"})
            end
            let(:flags) { ['--name', 'otter', '--settings', settings] }
            let(:kept_flags) do
              ['--name', 'otter1', '--settings', new_settings]
            end
            let(:off) { { 'id' => 'o1', 'flags' => flags } }
            let(:kept) { { 'id' => 'o1', 'flags' => kept_flags } }
            let(:row) do
              { 'name' => 'otter', 'roster' => roster_row, 'off' => off }
            end

            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(Files).entries(home) { ['CLAUDE.md'] }
              stub(check).call { true }
              stub(Aside).free_name('otter', registry, [], kit, home) do
                'otter1'
              end
              stub(Files).mkdir_p('/p/.claude/dudes')
              stub(Files).mv('/tmp/d/rm/o1/home', to)
              stub(roster).add
              mock(parked).put('otter1', kept)
            end

            it('moves the off flags to the new name and home') { sut.call }
          end

          context 'when a fork with no home has flags and the name is taken' do
            let(:fork) { { 'id' => 'o1', 'parent' => 'dude' } }
            let(:settings) { %({"hooks":"dude home_file /p/fig/CLAUDE.md"}) }
            let(:row) do
              { 'name' => 'otter', 'roster' => fork, 'off' => off }
            end
            let(:flags) { ['--name', 'otter', '--settings', settings] }
            let(:kept_flags) { ['--name', 'otter1', '--settings', settings] }
            let(:off) { { 'id' => 'o1', 'flags' => flags } }
            let(:kept) { { 'id' => 'o1', 'flags' => kept_flags } }
            let(:renamer) do
              Object.new.tap { |renamed| stub(renamed).call { kept_flags } }
            end

            before do
              stub(check).call { true }
              stub(Aside).free_name('otter', registry, [], kit, nil) do
                'otter1'
              end
              stub(roster).add
              mock(RenamedFlags).new('otter1', {}, {}) { renamer }
              mock(parked).put('otter1', kept)
            end

            it('renames the flags with no home to rename') { sut.call }
          end

          context 'when the folder holds only a fork local' do
            before do
              stub(Files).exist?('/tmp/d/rm/o1/home') { true }
              stub(Files).exist?(home) { true }
              stub(Files).entries(home) { ['CLAUDE.local.kit.md'] }
              stub(Files).mkdir_p('/p/.claude/dudes')
              stub(Files).mv('/tmp/d/rm/o1/home', home)
              mock(roster).add('dudes', 'otter', came)
            end

            it('gives otter') { sut.call }
          end

          context 'when a fork comes back with its local' do
            let(:fork) { 'otter ⑂ kit' }
            let(:local) { Object.new }
            let(:forked) { row.merge('name' => fork) }
            let(:sut) do
              described_class.new(
                fork, registry, kit: kit, roster: roster, parked: parked,
                rows: rows
              )
            end

            before do
              stub(rows).newest(fork) { '/tmp/d/rm/o1' }
              stub(Files).json('/tmp/d/rm/o1/row.json') { forked }
              stub(Birth::NameTaken).new(fork, registry, []) { check }
              stub(roster).add
              stub(Trash::Fork::Local).new(fork) { local }
              mock(local).give('/tmp/d/rm/o1')
            end

            it('gives the local of the fork back') { sut.call }
          end
        end
      end
    end
  end
end
