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
  let(:asks) { ['ship the demo, you know'] }

  before do
    stub(File).read(path) { local_text }
    stub(File).write(path, anything) { |_, text| written << text }
  end

  def apply
    sut.apply(lines, rulings, asks)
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
        sut.apply(['CUT Riley: ship it'], rulings, asks)
        expect(written).to be_empty
      end

      it 'adds only the ruling' do
        sut.apply(['ADD 1', 'CUT Riley: ship it'], rulings, asks)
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

    context 'when the local file is missing' do
      let(:lines) { ['ADD 1', 'CUT ship it'] }

      before do
        stub(File).read(path) { raise Errno::ENOENT }
      end

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when RILEY names an ask' do
      let(:lines) { ['RILEY 1'] }

      it 'replaces the riley line with the raw ask text' do
        apply
        expect(written).to eq(
          ["- Riley: ship the demo, you know\n## Rulings\n#{old_ruling}\n"]
        )
      end

      context 'when the raw ask has a line break' do
        let(:asks) { ["ship the demo\nnow"] }

        it 'joins the lines with a space' do
          apply
          expect(written.first).to start_with("- Riley: ship the demo now\n")
        end
      end

      context 'when the local has no riley line' do
        let(:local_text) { "notes\n## Rulings\n#{old_ruling}\n" }

        it 'inserts the riley line first' do
          apply
          expect(written).to eq(
            [
              "- Riley: ship the demo, you know\nnotes\n## Rulings\n" \
                           "#{old_ruling}\n"
            ]
          )
        end
      end

      context 'when the local has no riley line and a title' do
        let(:local_text) { "# Dude\nnotes\n" }

        it 'inserts the riley line after the title' do
          apply
          expect(written).to eq(
            ["# Dude\n- Riley: ship the demo, you know\nnotes\n"]
          )
        end
      end
    end

    context 'when RILEY+ names an ask' do
      let(:lines) { ['RILEY+ 1'] }

      it 'appends the raw ask text to the riley line' do
        apply
        expect(written).to eq(
          [
            "Riley: ship the parser ship the demo, you know\n" \
                       "## Rulings\n#{old_ruling}\n"
          ]
        )
      end

      context 'when the local has no riley line' do
        let(:local_text) { "notes\n" }

        it 'inserts the riley line with the raw ask text' do
          apply
          expect(written).to eq(["- Riley: ship the demo, you know\nnotes\n"])
        end
      end
    end

    context 'when RILEY names an index that does not exist' do
      let(:lines) { ['RILEY 2'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when a CUT and a RILEY are both given' do
      let(:lines) { ['CUT Riley: ship the parser', 'RILEY 1'] }

      it 'replaces the riley line and keeps it' do
        apply
        expect(written).to eq(
          ["- Riley: ship the demo, you know\n## Rulings\n#{old_ruling}\n"]
        )
      end
    end
  end
end
