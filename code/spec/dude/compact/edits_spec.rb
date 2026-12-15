require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/edits'

describe Dude::Compact::Edits do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/zorb/CLAUDE.local.md' }
  let(:local_text) do
    "Riley: ship the parser\n## Rulings\n- the human, Nov 18: \"old\"\n"
  end
  let(:old_ruling) { '- the human, Nov 18: "old"' }
  let(:new_ruling) { '- the human, Dec 1: "new"' }
  let(:written) { [] }
  let(:lines) { [] }
  let(:rulings) { [new_ruling] }

  before do
    stub(File).read(path) { local_text }
    stub(File).write(path, anything) { |_, text| written << text }
  end

  def apply
    sut.apply(lines, rulings)
  end

  describe '#apply' do
    context 'when a CUT matches a line exactly' do
      let(:local_text) { "Riley: ship the parser\nship it\n" }
      let(:lines) { ['CUT ship it'] }

      it 'removes that line' do
        apply
        expect(written).to eq(["Riley: ship the parser\n"])
      end
    end

    context 'when a CUT matches the riley line' do
      let(:lines) { ['CUT Riley: ship the parser'] }

      it 'leaves the riley line in place' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when a CUT matches the riley line and another line' do
      let(:local_text) { "Riley: ship the parser\nship it\n" }
      let(:lines) { ['CUT Riley: ship the parser', 'CUT ship it'] }

      it 'removes the other line only' do
        apply
        expect(written).to eq(["Riley: ship the parser\n"])
      end
    end

    context 'when a CUT matches no line' do
      let(:lines) { ['CUT Riley: ship it'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when the local has no riley line' do
      let(:local_text) { "notes\n## Rulings\n- the human, Nov 18: \"old\"\n" }

      it 'does not cut a riley CUT' do
        sut.apply(['CUT Riley: ship it'], rulings)
        expect(written).to be_empty
      end

      it 'adds only the ruling' do
        sut.apply(['ADD 1', 'CUT Riley: ship it'], rulings)
        expect(written).to eq(
          ["notes\n## Rulings\n#{new_ruling}\n#{old_ruling}\n"]
        )
      end
    end

    context 'when the CUT line is there twice' do
      let(:local_text) { "x\nx\n" }
      let(:lines) { ['CUT x'] }

      it 'removes one line only' do
        apply
        expect(written).to eq(["x\n"])
      end
    end

    context 'when an ADD is given and the heading is there' do
      let(:lines) { ['ADD 1'] }

      it 'puts the ruling under the heading' do
        apply
        expect(written).to eq(
          ["Riley: ship the parser\n## Rulings\n#{new_ruling}\n#{old_ruling}\n"]
        )
      end
    end

    context 'when an ADD is given and the heading is missing' do
      let(:local_text) { "Riley: ship the parser\n" }
      let(:lines) { ['ADD 1'] }

      it 'adds the heading and the ruling at the end' do
        apply
        expect(written).to eq(
          ["Riley: ship the parser\n## Rulings\n#{new_ruling}\n"]
        )
      end
    end

    context 'when an ADD names an index that does not exist' do
      let(:lines) { ['ADD 2'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when the lines hold no CUT or ADD' do
      let(:lines) { ['Riley: ship the parser', ''] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when there is no local path' do
      let(:path) { nil }
      let(:lines) { ['ADD 1'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end
  end
end
