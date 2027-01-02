module Dude
  module Dudes
    module Moves
      StubbedNameTaken = Birth::NameTaken
      StubbedRecord = Claude::Transcript::Record
      StubbedNotes = Trash::Fork::Notes
      StubbedMerge = Trash::Merge

      shared_context 'with a dude in the trash' do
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
        let(:row) { { 'name' => 'otter', 'roster' => roster_row } }
        let(:came) { roster_row.merge('removed' => true) }
        let(:named) { came.merge('was' => 'otter') }
        let(:merge) { Object.new }

        before do
          stub(StubbedNameTaken).new('otter', registry, []) { check }
          stub(check).call { false }
          stub(registry).removed { [] }
          stub(kit).live { [] }
          stub(registry).roster { {} }
          stub(rows).newest('otter') { '/tmp/d/rm/o1' }
          stub(Files).json('/tmp/d/rm/o1/row.json') { row }
          stub(Files).exist?('/tmp/d/rm/o1/home') { false }
          stub(Files).mktmpdir { '/tmp/t' }
          stub(Files).mv('/tmp/d/rm/o1', '/tmp/t')
          stub(StubbedRecord).new('o1') { transcript }
          stub(transcript).exist? { exists }
          stub(StubbedNotes).new { files }
          stub(files).back
          stub(StubbedMerge).new { merge }
          stub(merge).call
        end
      end
    end
  end
end
