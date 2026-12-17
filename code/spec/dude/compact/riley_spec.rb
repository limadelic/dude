require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/riley'

describe Dude::Compact::Riley do
  include RR::DSL

  let(:sut) { described_class.new(path) }
  let(:path) { '/proj/CLAUDE.local.md' }
  let(:riley) { '- Riley: blorp' }
  let(:lowercase_riley) { '- riley: blorp' }
  let(:bare_riley) { 'Riley: blorp' }
  let(:tight_riley) { '-Riley: blorp' }
  let(:file) { "notes\n#{riley}\n" }

  before do
    stub(File).read(path) { file }
  end

  describe '#line' do
    context 'when a local is found' do
      it 'returns the riley line of that local' do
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

    context 'when the riley line has trailing spaces' do
      let(:file) { "#{riley}   \n" }

      it 'returns the line stripped' do
        expect(sut.line).to eq(riley)
      end
    end

    context 'when riley is not at the start of a line' do
      let(:file) { "notes - Riley: x\n" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when the riley tag is lowercase' do
      let(:file) { "#{lowercase_riley}\n" }

      it 'returns the line' do
        expect(sut.line).to eq(lowercase_riley)
      end
    end

    context 'when the riley line has no dash' do
      let(:file) { "notes\n#{bare_riley}\n" }

      it 'returns the line' do
        expect(sut.line).to eq(bare_riley)
      end
    end

    context 'when the riley line has no space after the dash' do
      let(:file) { "#{tight_riley}\n" }

      it 'returns the line' do
        expect(sut.line).to eq(tight_riley)
      end
    end

    context 'when the local has no riley line' do
      let(:file) { "notes\nnothing here" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end
  end
end
