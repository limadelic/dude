require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/local'

describe Dude::Compact::Local do
  include RR::DSL

  let(:sut) { described_class.new(name, cwd) }
  let(:name) { 'frumble' }
  let(:cwd) { '/proj/frumble' }
  let(:root_local) { "#{cwd}/CLAUDE.local.md" }
  let(:silos_local) { "#{cwd}/silos/frumble/CLAUDE.local.md" }
  let(:claude_local) { "#{cwd}/.claude/silos/frumble/CLAUDE.local.md" }
  let(:kent_silos_local) { "#{cwd}/silos/kent/CLAUDE.local.md" }
  let(:fork_name) { 'frumble ⑂ zim' }
  let(:fork_local) { "#{cwd}/CLAUDE.local.zim.md" }
  let(:indexed_local) { "#{cwd}/zim/CLAUDE.local.md" }
  let(:index) { "# Locals\n\n- zim: zim/CLAUDE.local.md\n" }
  let(:elsewhere_local) { '/elsewhere/CLAUDE.local.md' }
  let(:files) { [root_local] }

  before do
    dont_allow(Dir).home
    stub(File).exist?(anything) { false }
    files.each { |file| stub(File).exist?(file) { true } }
    stub(File).read(anything) { index }
  end

  shared_examples 'a found local' do
    it 'returns the path of that local' do
      expect(sut.path).to eq(path)
    end
  end

  describe '#path' do
    let(:path) { root_local }

    it_behaves_like 'a found local'

    context 'when the local is in the silos dir' do
      let(:path) { silos_local }
      let(:files) { [silos_local] }

      it_behaves_like 'a found local'
    end

    context 'when the local is in the claude silos dir' do
      let(:path) { claude_local }
      let(:files) { [claude_local] }

      it_behaves_like 'a found local'
    end

    context 'when the cwd and the silos dir both hold a local' do
      let(:files) { [root_local, silos_local] }

      it 'returns the cwd local' do
        expect(sut.path).to eq(root_local)
      end
    end

    context 'when the cwd and the claude silos dir both hold a local' do
      let(:files) { [root_local, claude_local] }

      it 'returns the cwd local' do
        expect(sut.path).to eq(root_local)
      end
    end

    context 'when the silos dir and the claude silos dir both hold a local' do
      let(:path) { silos_local }
      let(:files) { [silos_local, claude_local] }

      it 'returns the silos local' do
        expect(sut.path).to eq(silos_local)
      end
    end

    context 'when the name has a dom prefix' do
      let(:name) { 'dude.kent' }
      let(:path) { kent_silos_local }
      let(:files) { [kent_silos_local] }

      it 'looks for the silo without the dom' do
        expect(sut.path).to eq(kent_silos_local)
      end
    end

    context 'when the local is outside the searched dirs' do
      let(:files) { [elsewhere_local] }

      it 'returns nil' do
        expect(sut.path).to be_nil
      end
    end

    context 'when the name is a fork with its own local' do
      let(:name) { fork_name }
      let(:path) { fork_local }
      let(:files) { [fork_local, root_local] }

      it_behaves_like 'a found local'
    end

    context 'when the name is a fork found by the index' do
      let(:name) { fork_name }
      let(:path) { indexed_local }
      let(:files) { [root_local, indexed_local] }

      it_behaves_like 'a found local'
    end

    context 'when the name is not the silo whose home is the cwd' do
      let(:name) { 'nag' }
      let(:cwd) { '/proj/silo' }
      let(:files) { [root_local] }

      it 'returns nil without the cwd local' do
        expect(sut.path).to be_nil
      end
    end

    context 'when the cwd is a dom dir with an emoji label' do
      let(:cwd) { '/proj/frumble🔴' }
      let(:path) { root_local }
      let(:files) { [root_local] }

      it_behaves_like 'a found local'
    end

    context 'when the name is a fork with no local' do
      let(:name) { fork_name }

      it 'returns nil without the parent local' do
        expect(sut.path).to be_nil
      end
    end
  end
end
