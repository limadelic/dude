require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/riley'

describe Dude::Compact::Riley do
  include RR::DSL

  let(:sut) { described_class.new(name, cwd) }
  let(:name) { 'frumble' }
  let(:cwd) { '/proj' }
  let(:path) { "#{cwd}/CLAUDE.local.md" }
  let(:file) { "notes\n- Riley: blorp\n" }

  before do
    stub(File).exist?(anything) { false }
    stub(File).exist?(path) { true }
    stub(File).read(anything) { file }
  end

  shared_examples 'a found local' do
    it 'returns the riley line of that local' do
      expect(sut.line).to eq('- Riley: blorp')
    end
  end

  describe '#line' do
    it_behaves_like 'a found local'

    context 'when the local is in the silos dir' do
      let(:path) { "#{cwd}/silos/frumble/CLAUDE.local.md" }

      it_behaves_like 'a found local'
    end

    context 'when the local is in the claude silos dir' do
      let(:path) { "#{cwd}/.claude/silos/frumble/CLAUDE.local.md" }

      it_behaves_like 'a found local'
    end

    context 'when two locals exist' do
      let(:silos) { "#{cwd}/silos/frumble/CLAUDE.local.md" }

      before do
        stub(File).exist?(silos) { true }
        stub(File).read(path) { "- Riley: root\n" }
        stub(File).read(silos) { "- Riley: silos\n" }
      end

      it 'returns the first hit' do
        expect(sut.line).to eq('- Riley: root')
      end
    end

    context 'when the cwd and the claude silos dir both hold a local' do
      let(:claude) { "#{cwd}/.claude/silos/frumble/CLAUDE.local.md" }

      before do
        stub(File).exist?(claude) { true }
        stub(File).read(path) { "- Riley: root\n" }
        stub(File).read(claude) { "- Riley: claude\n" }
      end

      it 'returns the cwd line' do
        expect(sut.line).to eq('- Riley: root')
      end
    end

    context 'when the name has a dom prefix' do
      let(:name) { 'dude.kent' }
      let(:path) { "#{cwd}/silos/kent/CLAUDE.local.md" }

      it 'looks for the silo without the dom' do
        expect(sut.line).to eq('- Riley: blorp')
      end
    end

    context 'when the name is a fork' do
      let(:name) { 'frumble ⑂ zim' }
      let(:path) { "#{cwd}/CLAUDE.local.zim.md" }
      let(:file) { "- Riley: zim task\n" }

      it 'returns the riley line of the fork local' do
        expect(sut.line).to eq('- Riley: zim task')
      end
    end

    context 'when the fork local is in the silo dir without the fork' do
      let(:name) { 'frumble ⑂ zim' }
      let(:path) { "#{cwd}/silos/frumble/CLAUDE.local.zim.md" }
      let(:file) { "- Riley: zim task\n" }

      it 'returns the riley line of the fork local' do
        expect(sut.line).to eq('- Riley: zim task')
      end
    end

    context 'when the local is only under the home dir' do
      let(:home) { '/fake/home' }
      let(:path) { "#{home}/silos/frumble/CLAUDE.local.md" }

      before do
        stub(Dir).home { home }
      end

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when no local exists' do
      let(:path) { '/elsewhere/CLAUDE.local.md' }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when the riley line has trailing spaces' do
      let(:file) { "- Riley: blorp   \n" }

      it 'returns the line stripped' do
        expect(sut.line).to eq('- Riley: blorp')
      end
    end

    context 'when riley is not at the start of a line' do
      let(:file) { "notes - Riley: x\n" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end

    context 'when the riley tag is lowercase' do
      let(:file) { "- riley: blorp\n" }

      it 'returns the line' do
        expect(sut.line).to eq('- riley: blorp')
      end
    end

    context 'when the local file has no riley line' do
      let(:file) { "notes\nnothing here" }

      it 'returns nil' do
        expect(sut.line).to be_nil
      end
    end
  end
end
