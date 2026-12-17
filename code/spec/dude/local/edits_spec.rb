require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/edits'

describe Dude::Local::Edits do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/zorb/CLAUDE.local.md' }
  let(:local_text) do
    "Riley: ship the parser\n## Rulings\n- Nov 18, the human: \"old\"\n"
  end
  let(:old_ruling) { '- Nov 18, the human: "old"' }
  let(:new_ruling) { '- new' }
  let(:new_riley) { '"new"' }
  let(:written) { [] }
  let(:lines) { [] }
  let(:rulings) { ['new'] }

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

    context 'when a CUT matches a line that quotes the human' do
      let(:lines) { ["CUT #{old_ruling}"] }

      it 'keeps the quote' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when a CUT matches a line that quotes a log name' do
      let(:local_text) { "- \"log per fork with fork name\"\n" }
      let(:lines) { ['CUT - "log per fork with fork name"'] }

      it 'keeps the quote' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when a CUT matches a line with a human label and a quote' do
      let(:local_text) { "- Human: \"x\"\n" }
      let(:lines) { ['CUT - Human: "x"'] }

      it 'keeps the quote' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when a CUT matches a plain line with no quote' do
      let(:local_text) { "Riley: ship the parser\n- ship it\n" }
      let(:lines) { ['CUT - ship it'] }

      it 'removes that line' do
        apply
        expect(written).to eq(["Riley: ship the parser\n"])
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

      it 'puts the raw ruling after the last line of the rulings' do
        apply
        expect(written).to eq(
          ["Riley: ship the parser\n## Rulings\n#{old_ruling}\n#{new_ruling}\n"]
        )
      end
    end

    context 'when the ask of an ADD is already in the local' do
      let(:local_text) { "## Rulings\n- new\n" }
      let(:lines) { ['ADD 1'] }

      it 'skips the add' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when the local has a longer line that starts with the add' do
      let(:local_text) { "- ship the parser now\n" }
      let(:rulings) { ['ship the parser'] }
      let(:lines) { ['ADD 1'] }

      it 'writes the add as its own line' do
        apply
        expect(written).to eq(["- ship the parser now\n- ship the parser\n"])
      end
    end

    context 'when the local quotes the add words inside a longer quote' do
      let(:local_text) { "## Rulings\n- Nov 18, the human: \"not now\"\n" }
      let(:rulings) { ['no'] }
      let(:lines) { ['ADD 1'] }

      it 'writes the add' do
        apply
        expect(written).to eq(
          [
            "## Rulings\n- Nov 18, the human: \"not now\"\n" \
            "- no\n"
          ]
        )
      end
    end

    context 'when the local quotes the add words with another date' do
      let(:local_text) { "## Rulings\n- no\n" }
      let(:rulings) { ['no'] }
      let(:lines) { ['ADD 1'] }

      it 'skips the add' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when the local has an empty quote and the add has no quote' do
      let(:local_text) { "## Rulings\n- Nov 18, the human: \"\"\n" }
      let(:rulings) { ['plain ask'] }
      let(:lines) { ['ADD 1'] }

      it 'writes the add' do
        apply
        expect(written).to eq(
          ["## Rulings\n- Nov 18, the human: \"\"\n- plain ask\n"]
        )
      end
    end

    context 'when a RILEY and an ADD name the same ask' do
      let(:local_text) do
        "## Riley\nRiley: old\n## Rulings\n#{old_ruling}\n"
      end
      let(:lines) { ['RILEY 1', 'ADD 1'] }

      it 'writes the ask once' do
        apply
        expect(written.join.scan(new_ruling).size).to eq(1)
      end
    end

    context 'when the rulings are followed by another section and a riley' do
      let(:local_text) do
        "## Rulings\n#{old_ruling}\n## Other\nx\n" \
          "## Riley\nRiley: ship the parser\n"
      end
      let(:lines) { ['ADD 1'] }

      it 'puts the ruling in the rulings, not before the riley' do
        apply
        expect(written).to eq(
          [
            "## Rulings\n#{old_ruling}\n#{new_ruling}\n## Other\nx\n" \
            "## Riley\nRiley: ship the parser\n"
          ]
        )
      end
    end

    context 'when the riley section comes before the rulings' do
      let(:local_text) do
        "## Riley\nRiley: ship the parser\n## Rulings\n#{old_ruling}\n"
      end
      let(:lines) { ['ADD 1'] }

      it 'puts the ruling before the riley section' do
        apply
        expect(written).to eq(
          [
            "#{new_ruling}\n## Riley\nRiley: ship the parser\n" \
            "## Rulings\n#{old_ruling}\n"
          ]
        )
      end
    end

    context 'when an ADD is given and the heading is missing' do
      let(:local_text) { "Riley: ship the parser\n" }
      let(:lines) { ['ADD 1'] }

      it 'adds the ruling at the end and no heading' do
        apply
        expect(written).to eq(["Riley: ship the parser\n#{new_ruling}\n"])
      end
    end

    context 'when two ADDs are given' do
      let(:rulings) { ['new', 'two'] }
      let(:local_text) { "## Rulings\n#{old_ruling}\n" }
      let(:lines) { ['ADD 1', 'ADD 2'] }

      it 'keeps the inserts in line order' do
        apply
        expect(written).to eq(
          ["## Rulings\n#{old_ruling}\n#{new_ruling}\n- two\n"]
        )
      end
    end

    context 'when the file ends with a riley section' do
      let(:local_text) { "notes\n## Riley\nRiley: ship the parser\n" }
      let(:lines) { ['ADD 1'] }

      it 'puts the ruling just before the riley section' do
        apply
        expect(written).to eq(
          ["notes\n#{new_ruling}\n## Riley\nRiley: ship the parser\n"]
        )
      end
    end

    context 'when the riley section follows the rulings' do
      let(:local_text) do
        "## Rulings\n#{old_ruling}\n## Riley\nRiley: ship the parser\n"
      end
      let(:lines) { ['ADD 1'] }

      it 'puts the ruling before the riley section' do
        apply
        expect(written).to eq(
          [
            "## Rulings\n#{old_ruling}\n#{new_ruling}\n" \
            "## Riley\nRiley: ship the parser\n"
          ]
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

    context 'when RILEY and RILEY+ name asks' do
      let(:lines) { ['RILEY 1', 'RILEY+ 1'] }

      it 'writes no riley line' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when RILEY names an ask and the riley section is there' do
      let(:local_text) do
        "## Rulings\n#{old_ruling}\n## Riley\n#{old_ruling}\n"
      end
      let(:lines) { ['RILEY 1'] }

      it 'replaces the riley body with the ask' do
        apply
        expect(written).to eq(
          ["## Rulings\n#{old_ruling}\n## Riley\n#{new_riley}\n"]
        )
      end
    end

    context 'when RILEY names an ask and another heading follows the riley' do
      let(:local_text) { "## Riley\n\n#{old_ruling}\n\n## Other\nx\n" }
      let(:lines) { ['RILEY 1'] }

      it 'keeps the heading that follows' do
        apply
        expect(written).to eq(["## Riley\n#{new_riley}\n\n## Other\nx\n"])
      end
    end

    context 'when RILEY names an ask and there is no riley section' do
      let(:local_text) { "## Rulings\n#{old_ruling}\n" }
      let(:lines) { ['RILEY 1'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when RILEY names a ask with newlines' do
      let(:rulings) { ["line one\nline two"] }
      let(:local_text) { "## Riley\n#{old_ruling}\n" }
      let(:lines) { ['RILEY 1'] }

      it 'writes the ask word for word' do
        apply
        expect(written).to eq(["## Riley\n\"#{rulings.first}\"\n"])
      end
    end

    context 'when RILEY+ names an ask and the riley section is there' do
      let(:local_text) { "## Riley\n#{old_ruling}\n" }
      let(:lines) { ['RILEY+ 1'] }

      it 'appends the ask to the riley body' do
        apply
        expect(written).to eq(["## Riley\n#{old_ruling}\n#{new_riley}\n"])
      end
    end

    context 'when RILEY+ names an ask and the riley body has blank lines' do
      let(:local_text) { "## Riley\n\n#{old_ruling}\n\n## Other\nx\n" }
      let(:lines) { ['RILEY+ 1'] }

      it 'drops the blank lines of the riley body' do
        apply
        expect(written).to eq(
          ["## Riley\n#{old_ruling}\n#{new_riley}\n\n## Other\nx\n"]
        )
      end
    end

    context 'when RILEY+ names an ask and there is no riley section' do
      let(:local_text) { "## Rulings\n#{old_ruling}\n" }
      let(:lines) { ['RILEY+ 1'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when RILEY names an ask and ADD names another' do
      let(:rulings) { ['new', 'two'] }
      let(:local_text) { "## Riley\n#{old_ruling}\n" }
      let(:lines) { ['RILEY 2', 'ADD 1'] }

      it 'keeps the added ruling before the riley section' do
        apply
        expect(written).to eq(
          ["#{new_ruling}\n## Riley\n\"two\"\n"]
        )
      end
    end
  end
end
