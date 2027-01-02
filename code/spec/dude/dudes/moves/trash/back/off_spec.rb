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

        let(:off_row) { { 'id' => 'o1', 'cwd' => '/p' } }

        describe '#call' do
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
