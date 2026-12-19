require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/riley'

describe Dude::Local::Riley do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/proj/CLAUDE.local.md' }
  let(:riley) { '- riley: blorp' }
  let(:file) { "## Riley\n#{riley}\n## Todo\n- todo: x\n" }

  before do
    stub(File).read(path) { file }
  end

  describe '#line' do
    context 'when a local is found' do
      it 'returns the body under the riley heading' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when no local is found' do
      let(:path) { nil }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when the local file is missing' do
      before do
        stub(File).read(path) { raise Errno::ENOENT }
      end

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when the body has more than one row' do
      let(:file) { "## Riley\n- a: 1\n- b: 2\n## Todo\n" }

      it 'returns the rows as they are' do
        expect(sut.line).to eq("- a: 1\n- b: 2")
      end
    end

    context 'when the riley heading has trailing spaces' do
      let(:file) { "## Riley   \n#{riley}\n## Todo\n" }

      it 'returns the body' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when the local has CRLF line endings' do
      let(:file) { "## Riley\r\n#{riley}\r\n## Todo\r\n" }

      it 'returns the body without carriage returns' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when the heading is another case' do
      let(:file) { "## riley\n#{riley}\n" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when the heading is level 1' do
      let(:file) { "# Riley\n#{riley}\n" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when the heading is level 3' do
      let(:file) { "### Riley\n#{riley}\n" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when a level 1 heading follows the body' do
      let(:file) { "## Riley\n#{riley}\n# Other\n- other: y\n" }

      it 'stops the body there' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when a level 3 heading follows the body' do
      let(:file) { "## Riley\n#{riley}\n### Notes\n- note: z\n" }

      it 'stops the body there' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when a # row is inside a code fence' do
      let(:file) { "## Riley\n```\n# not a heading\n```\n#{riley}\n## Todo\n" }

      it 'keeps the fenced rows in the body' do
        expect(sut.line).to eq("```\n# not a heading\n```\n#{riley}")
      end
    end

    context 'when a ~~~ row is inside a ``` fence' do
      let(:file) { "## Riley\n```\n~~~\n# x\n```\n#{riley}\n## Todo\n" }

      it 'keeps the fenced rows in the body' do
        expect(sut.line).to eq("```\n~~~\n# x\n```\n#{riley}")
      end
    end

    context 'when a ``` row is inside a ~~~ fence' do
      let(:file) { "## Riley\n~~~\n```\n# x\n~~~\n#{riley}\n## Todo\n" }

      it 'keeps the fenced rows in the body' do
        expect(sut.line).to eq("~~~\n```\n# x\n~~~\n#{riley}")
      end
    end

    context 'when a shorter mark is inside a longer fence' do
      let(:file) { "## Riley\n````\n```\n# x\n````\n#{riley}\n## Todo\n" }

      it 'keeps the fenced rows in the body' do
        expect(sut.line).to eq("````\n```\n# x\n````\n#{riley}")
      end
    end

    context 'when a fence opens with a language word' do
      let(:file) { "## Riley\n```ruby\n# x\n```\n#{riley}\n## Todo\n" }

      it 'keeps the fenced rows in the body' do
        expect(sut.line).to eq("```ruby\n# x\n```\n#{riley}")
      end
    end

    context 'when an inline code row is in the body' do
      let(:file) { "## Riley\n```x```\n#{riley}\n## Todo\n" }

      it 'stops the body at the next heading' do
        expect(sut.line).to eq("```x```\n#{riley}")
      end
    end

    context 'when an inline code row is above the riley heading' do
      let(:file) { "```x```\n## Riley\n#{riley}\n## Todo\n" }

      it 'returns the body' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when a backtick fence has a backtick after the marks' do
      let(:file) { "## Riley\n```a`b\n#{riley}\n## Todo\n" }

      it 'opens no fence' do
        expect(sut.line).to eq("```a`b\n#{riley}")
      end
    end

    context 'when a tilde fence has a backtick after the marks' do
      let(:file) { "## Riley\n~~~a`b\n# x\n~~~\n#{riley}\n## Todo\n" }

      it 'keeps the fenced rows in the body' do
        expect(sut.line).to eq("~~~a`b\n# x\n~~~\n#{riley}")
      end
    end

    context 'when a closing row has trailing spaces' do
      let(:file) { "## Riley\n```\n# x\n```   \n#{riley}\n## Todo\n" }

      it 'closes the fence' do
        expect(sut.line).to eq("```\n# x\n```\n#{riley}")
      end
    end

    context 'when a fence is not closed' do
      let(:file) { "## Riley\n```\n# x\n#{riley}\n" }

      it 'keeps every row after it in the body' do
        expect(sut.line).to eq("```\n# x\n#{riley}")
      end
    end

    context 'when a closing row has text after the marks' do
      let(:file) { "## Riley\n```\n```ruby\n# x\n```\n#{riley}\n## Todo\n" }

      it 'keeps the fence open past that row' do
        expect(sut.line).to eq("```\n```ruby\n# x\n```\n#{riley}")
      end
    end

    context 'when two fences sit in the body before a heading' do
      let(:file) do
        "## Riley\n```\n# a\n```\n~~~\n# b\n~~~\n#{riley}\n## Todo\n"
      end

      it 'keeps both fences in the body' do
        expect(sut.line).to eq("```\n# a\n```\n~~~\n# b\n~~~\n#{riley}")
      end
    end

    context 'when a body row has trailing spaces' do
      let(:file) { "## Riley\n#{riley}   \n## Todo\n" }

      it 'returns the row without them' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when the body has blank lines at its edges' do
      let(:file) { "## Riley\n\n#{riley}\n\n## Todo\n" }

      it 'returns the body without the blank edges' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when riley is the last section' do
      let(:file) { "## Todo\n- todo: x\n## Riley\n#{riley}\n" }

      it 'returns the body' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when the riley section is absent' do
      let(:file) { "notes\n## Todo\n- todo: x\n" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when the riley section is empty' do
      let(:file) { "## Riley\n\n\n## Todo\n" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when the local has only the old riley line' do
      let(:file) { "Riley: blorp\n" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end
  end
end
