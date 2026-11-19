require_relative '../../spec_helper'
require_relative '../../../lib/dude/compact/local'

describe Dude::Compact::Local do
  include RR::DSL

  let(:sut) { described_class.new(name, cwd) }
  let(:name) { 'frumble' }
  let(:fork_name) { 'frumble ⑂ zim' }
  let(:cwd) { '/proj' }
  let(:root_local) { "#{cwd}/CLAUDE.local.md" }
  let(:silos_local) { "#{cwd}/silos/frumble/CLAUDE.local.md" }
  let(:claude_local) { "#{cwd}/.claude/silos/frumble/CLAUDE.local.md" }
  let(:fork_root_local) { "#{cwd}/CLAUDE.local.zim.md" }
  let(:fork_silos_local) { "#{cwd}/silos/frumble/CLAUDE.local.zim.md" }
  let(:kent_silos_local) { "#{cwd}/silos/kent/CLAUDE.local.md" }
  let(:elsewhere_local) { '/elsewhere/CLAUDE.local.md' }
  let(:path) { root_local }

  before do
    dont_allow(Dir).home
    dont_allow(File).expand_path(anything)
    stub(File).exist?(anything) { false }
    stub(File).exist?(path) { true }
  end

  shared_examples 'a found local' do
    it 'returns the path of that local' do
      expect(sut.path).to eq(path)
    end
  end

  describe '#path' do
    it_behaves_like 'a found local'

    context 'when the local is in the silos dir' do
      let(:path) { silos_local }

      it_behaves_like 'a found local'
    end

    context 'when the local is in the claude silos dir' do
      let(:path) { claude_local }

      it_behaves_like 'a found local'
    end

    context 'when the cwd and the silos dir both hold a local' do
      before { stub(File).exist?(silos_local) { true } }

      it 'returns the cwd local' do
        expect(sut.path).to eq(root_local)
      end
    end

    context 'when the cwd and the claude silos dir both hold a local' do
      before { stub(File).exist?(claude_local) { true } }

      it 'returns the cwd local' do
        expect(sut.path).to eq(root_local)
      end
    end

    context 'when the silos dir and the claude silos dir both hold a local' do
      let(:path) { silos_local }

      before { stub(File).exist?(claude_local) { true } }

      it 'returns the silos local' do
        expect(sut.path).to eq(silos_local)
      end
    end

    context 'when the name has a dom prefix' do
      let(:name) { 'dude.kent' }
      let(:path) { kent_silos_local }

      it 'looks for the silo without the dom' do
        expect(sut.path).to eq(kent_silos_local)
      end
    end

    context 'when the name is a fork' do
      let(:name) { fork_name }
      let(:path) { fork_root_local }

      it_behaves_like 'a found local'
    end

    context 'when the fork local is in the silo dir without the fork' do
      let(:name) { fork_name }
      let(:path) { fork_silos_local }

      it_behaves_like 'a found local'
    end

    context 'when the local is outside the searched dirs' do
      let(:path) { elsewhere_local }

      it 'returns nil' do
        expect(sut.path).to be_nil
      end
    end
  end
end
