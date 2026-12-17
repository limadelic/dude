require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/edits'

describe Dude::Local::Edits do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/zorb/CLAUDE.local.md' }
  let(:local_text) do
    "Riley: ship the parser\n## Rulings\n- old: x\n"
  end
  let(:new_ruling) { '- dude: new' }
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
    context 'when a CUT names a key the run adds' do
      let(:local_text) { "Riley: ship the parser\n- stale: old\n- keep: x\n" }
      let(:lines) { ['CUT - stale: old', 'ADD stale: new'] }

      it 'removes the cut line and adds the new one' do
        apply
        expect(written).to eq(
          ["Riley: ship the parser\n- keep: x\n- stale: new\n"]
        )
      end
    end

    context 'when a CUT names a key the run does not add' do
      let(:local_text) { "- rulings: X\n- dude local: Y\n" }
      let(:lines) { ['CUT rulings: X'] }

      it 'keeps the line' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when an ADD key is the name of a Locals row' do
      let(:local_text) do
        "# Locals\n- pro: /zorb/x.md\n## Rulings\n- old: x\n"
      end
      let(:lines) { ['ADD pro: new'] }

      it 'adds the ruling and keeps the Locals row' do
        apply
        expect(written).to eq(
          ["# Locals\n- pro: /zorb/x.md\n## Rulings\n- old: x\n- pro: new\n"]
        )
      end
    end

    context 'when a CUT key is the name of a Locals row' do
      let(:local_text) do
        "# Locals\n- pro: /zorb/x.md\n## Rulings\n- old: x\n"
      end
      let(:lines) { ['CUT - pro: /zorb/x.md', 'ADD pro: new'] }

      it 'keeps the Locals row and adds the ruling' do
        apply
        expect(written).to eq(
          ["# Locals\n- pro: /zorb/x.md\n## Rulings\n- old: x\n- pro: new\n"]
        )
      end
    end

    context 'when the file ends with a Locals section' do
      let(:local_text) { "# Locals\n- pro: /zorb/x.md\n" }
      let(:lines) { ['ADD dude: new'] }

      it 'puts the ruling above the Locals section' do
        apply
        expect(written).to eq(
          ["#{new_ruling}\n# Locals\n- pro: /zorb/x.md\n"]
        )
      end
    end

    context 'when a CUT has no key' do
      let(:local_text) { "Riley: ship the parser\nship it\n" }
      let(:lines) { ['CUT ship it'] }

      it 'keeps the line' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when a CUT matches the riley line' do
      let(:lines) { ['CUT Riley: ship the parser'] }

      it 'leaves the riley line in place' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when a CUT matches a line that quotes the human' do
      let(:local_text) { "## Rulings\n- Nov 18, the human: \"old\"\n" }
      let(:lines) { ['CUT - Nov 18, the human: "old"'] }

      it 'keeps the quote' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when an ADD has no key' do
      let(:lines) { ['ADD 1'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when an ADD is a sentence with a comma before the colon' do
      let(:local_text) { "- rulings: X\n- dude local: Y\n" }
      let(:lines) { ['ADD Ok, I expect the parser: ship it'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when an ADD names the riley key' do
      let(:lines) { ['ADD Riley: ship it'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when the ADD key is in the local' do
      let(:local_text) do
        "Riley: ship the parser\n- dude local: Y\n- rulings: X\n"
      end
      let(:lines) { ['ADD dude local: Z'] }

      it 'replaces that line in place' do
        apply
        expect(written).to eq(
          ["Riley: ship the parser\n- dude local: Z\n- rulings: X\n"]
        )
      end
    end

    context 'when the repro of a keyless add, a keyed add and a cut' do
      let(:local_text) { "- rulings: X\n- dude local: Y\n" }
      let(:lines) do
        [
          'ADD Ok, I expect the parser: ship it',
          'ADD dude local: Z',
          'CUT rulings: X'
        ]
      end

      it 'replaces dude local, keeps rulings and writes no keyless line' do
        apply
        expect(written).to eq(["- rulings: X\n- dude local: Z\n"])
      end
    end

    context 'when the ADD key is new and the heading is there' do
      let(:local_text) { "## Rulings\n- old: x\n" }
      let(:lines) { ['ADD dude: new'] }

      it 'puts the line after the last line of the rulings' do
        apply
        expect(written).to eq(["## Rulings\n- old: x\n#{new_ruling}\n"])
      end
    end

    context 'when the rulings end with a blank line above the riley' do
      let(:local_text) do
        "## Rulings\n- old: x\n\n## Riley\nRiley: ship\n"
      end
      let(:lines) { ['ADD dude: new'] }

      it 'puts the ruling after the last keyed line, above the blank line' do
        apply
        expect(written).to eq(
          ["## Rulings\n- old: x\n#{new_ruling}\n\n## Riley\nRiley: ship\n"]
        )
      end
    end

    context 'when the rulings end with a blank line above another section' do
      let(:local_text) { "## Rulings\n- old: x\n\n## Other\nx\n" }
      let(:lines) { ['ADD dude: new'] }

      it 'puts the ruling after the last keyed line, above the blank line' do
        apply
        expect(written).to eq(
          ["## Rulings\n- old: x\n#{new_ruling}\n\n## Other\nx\n"]
        )
      end
    end

    context 'when the rulings are empty and a keyed line sits above them' do
      let(:local_text) { "- silo: x\n## Rulings\n\n## Other\nx\n" }
      let(:lines) { ['ADD dude: new'] }

      it 'puts the ruling in the rulings, not above the heading' do
        apply
        expect(written).to eq(
          ["- silo: x\n## Rulings\n\n#{new_ruling}\n## Other\nx\n"]
        )
      end
    end

    context 'when a keyed line sits in a section after the rulings' do
      let(:local_text) do
        "## Rulings\n- old: x\n## Other\n- other: y\n" \
          "## Riley\nRiley: s\n"
      end
      let(:lines) { ['ADD dude: new'] }

      it 'keeps the ruling inside the rulings section' do
        apply
        expect(written).to eq(
          [
            "## Rulings\n- old: x\n#{new_ruling}\n## Other\n- other: y\n" \
            "## Riley\nRiley: s\n"
          ]
        )
      end
    end

    context 'when the ADD key is new and the heading is missing' do
      let(:local_text) { "Riley: ship the parser\n" }
      let(:lines) { ['ADD dude: new'] }

      it 'adds the line at the end' do
        apply
        expect(written).to eq(["Riley: ship the parser\n#{new_ruling}\n"])
      end
    end

    context 'when the same key is added twice' do
      let(:lines) { ['ADD dude: one', 'ADD dude: new'] }

      it 'keeps the last words in one line' do
        apply
        expect(written).to eq(
          ["Riley: ship the parser\n## Rulings\n- old: x\n#{new_ruling}\n"]
        )
      end
    end

    context 'when an ADD has a swear word' do
      let(:lines) { ['ADD foo: this fucking parser'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when an ADD key has a swear word' do
      let(:lines) { ['ADD shit fucking: ship it'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when a RILEY ask has a swear word' do
      let(:local_text) do
        "## Riley\n- old: x\n"
      end
      let(:rulings) { ['this fucking parser'] }
      let(:lines) { ['RILEY 1'] }

      it 'writes no riley line' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when the local holds two lines with the ADD key' do
      let(:local_text) { "- foo: a\n- foo: b\n" }
      let(:lines) { ['ADD foo: c'] }

      it 'keeps one line for the key with the new words' do
        apply
        expect(written).to eq(["- foo: c\n"])
      end
    end

    context 'when the ADD line is already in the local' do
      let(:local_text) { "## Rulings\n- dude: new\n" }
      let(:lines) { ['ADD dude: new'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when the ADD words have double quotes' do
      let(:lines) { ['ADD dude: say "hi"'] }

      it 'writes the words with single quotes' do
        apply
        expect(written).to eq(
          ["Riley: ship the parser\n## Rulings\n- old: x\n- dude: say 'hi'\n"]
        )
      end
    end

    context 'when the rulings are followed by another section and a riley' do
      let(:local_text) do
        "## Rulings\n- old: x\n## Other\nx\n" \
          "## Riley\nRiley: ship the parser\n"
      end
      let(:lines) { ['ADD dude: new'] }

      it 'puts the ruling in the rulings, not before the riley' do
        apply
        expect(written).to eq(
          [
            "## Rulings\n- old: x\n#{new_ruling}\n## Other\nx\n" \
            "## Riley\nRiley: ship the parser\n"
          ]
        )
      end
    end

    context 'when the riley section comes before the rulings' do
      let(:local_text) do
        "## Riley\nRiley: ship the parser\n## Rulings\n- old: x\n"
      end
      let(:lines) { ['ADD dude: new'] }

      it 'puts the ruling before the riley section' do
        apply
        expect(written).to eq(
          [
            "#{new_ruling}\n## Riley\nRiley: ship the parser\n" \
            "## Rulings\n- old: x\n"
          ]
        )
      end
    end

    context 'when the add is new and a blank line sits above the riley' do
      let(:local_text) do
        "- silo: each silo has one local file\n\n" \
          "## Riley\nRiley: ship the parser\n"
      end
      let(:lines) { ['ADD commit: every commit message is under 10 words'] }

      it 'puts the ruling after the last keyed line, above the blank line' do
        apply
        expect(written).to eq(
          [
            "- silo: each silo has one local file\n" \
            "- commit: every commit message is under 10 words\n\n" \
            "## Riley\nRiley: ship the parser\n"
          ]
        )
      end
    end

    context 'when two keys are added' do
      let(:local_text) { "## Rulings\n- old: x\n" }
      let(:lines) { ['ADD dude: new', 'ADD two: two'] }

      it 'keeps the inserts in line order' do
        apply
        expect(written).to eq(
          ["## Rulings\n- old: x\n#{new_ruling}\n- two: two\n"]
        )
      end
    end

    context 'when the file ends with a riley section' do
      let(:local_text) { "notes\n## Riley\nRiley: ship the parser\n" }
      let(:lines) { ['ADD dude: new'] }

      it 'puts the ruling just before the riley section' do
        apply
        expect(written).to eq(
          ["notes\n#{new_ruling}\n## Riley\nRiley: ship the parser\n"]
        )
      end
    end

    context 'when there is no local path' do
      let(:path) { nil }
      let(:lines) { ['ADD dude: new'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when the local file is missing' do
      let(:lines) { ['ADD dude: new'] }

      before do
        stub(File).read(path) { raise Errno::ENOENT }
      end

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

    context 'when RILEY and RILEY+ name asks' do
      let(:lines) { ['RILEY 1', 'RILEY+ 1'] }

      it 'writes no riley line' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when RILEY names an ask and the riley section is there' do
      let(:local_text) do
        "## Rulings\n- old: x\n## Riley\n- old: x\n"
      end
      let(:lines) { ['RILEY 1'] }

      it 'replaces the riley body with the ask' do
        apply
        expect(written).to eq(
          ["## Rulings\n- old: x\n## Riley\n#{new_riley}\n"]
        )
      end
    end

    context 'when RILEY names an ask and another heading follows the riley' do
      let(:local_text) { "## Riley\n\n- old: x\n\n## Other\nx\n" }
      let(:lines) { ['RILEY 1'] }

      it 'keeps the heading that follows' do
        apply
        expect(written).to eq(["## Riley\n#{new_riley}\n\n## Other\nx\n"])
      end
    end

    context 'when RILEY names an ask and there is no riley section' do
      let(:local_text) { "## Rulings\n- old: x\n" }
      let(:lines) { ['RILEY 1'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when RILEY names a ask with newlines' do
      let(:rulings) { ["line one\nline two"] }
      let(:local_text) { "## Riley\n- old: x\n" }
      let(:lines) { ['RILEY 1'] }

      it 'writes the ask word for word' do
        apply
        expect(written).to eq(["## Riley\n\"#{rulings.first}\"\n"])
      end
    end

    context 'when RILEY+ names an ask and the riley section is there' do
      let(:local_text) { "## Riley\n- old: x\n" }
      let(:lines) { ['RILEY+ 1'] }

      it 'appends the ask to the riley body' do
        apply
        expect(written).to eq(["## Riley\n- old: x\n#{new_riley}\n"])
      end
    end

    context 'when RILEY+ names an ask and the riley body has blank lines' do
      let(:local_text) { "## Riley\n\n- old: x\n\n## Other\nx\n" }
      let(:lines) { ['RILEY+ 1'] }

      it 'drops the blank lines of the riley body' do
        apply
        expect(written).to eq(
          ["## Riley\n- old: x\n#{new_riley}\n\n## Other\nx\n"]
        )
      end
    end

    context 'when RILEY+ names an ask and there is no riley section' do
      let(:local_text) { "## Rulings\n- old: x\n" }
      let(:lines) { ['RILEY+ 1'] }

      it 'writes nothing' do
        apply
        expect(written).to be_empty
      end
    end

    context 'when RILEY names an ask and ADD names another key' do
      let(:rulings) { ['new', 'two'] }
      let(:local_text) { "## Riley\n- old: x\n" }
      let(:lines) { ['RILEY 2', 'ADD dude: new'] }

      it 'keeps the added line before the riley section' do
        apply
        expect(written).to eq(
          ["#{new_ruling}\n## Riley\n\"two\"\n"]
        )
      end
    end
  end
end
