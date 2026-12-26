require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/caller_local'

describe Dude::Helpers::CallerLocal do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
  let(:registry) { Object.new }
  let(:session) { Object.new }
  let(:roster) { { 'wren' => { 'type' => 'solo' } } }
  let(:local) { '/home/fig/.claude/silos/wren/CLAUDE.local.md' }

  before do
    stub(registry).roster { roster }
    stub(registry).parentage { Dude::Dudes::Parentage.new(roster) }
    stub(Dude::Local::Session).current { session }
    stub(session).name { 'wren' }
  end

  describe '#name' do
    it 'is the name of the session' do
      expect(sut.name).to eq 'wren'
    end
  end

  describe '#dom' do
    it 'is the dom of the caller row' do
      roster['wren']['dom'] = 'fig'

      expect(sut.dom).to eq 'fig'
    end

    it 'is the dom of the parent when the caller is a fork with no dom' do
      roster['wren']['dom'] = 'fig'
      roster['wren ⑂ tern'] = {
        'id' => 't1', 'parent' => 'wren', 'fork' => 'tern'
      }
      stub(session).name { 'wren ⑂ tern' }

      expect(sut.dom).to eq 'fig'
    end

    context 'when the caller has no row' do
      let(:roster) { {} }

      it 'is nil' do
        expect(sut.dom).to be_nil
      end
    end
  end

  describe '#path' do
    context 'when the caller has a row' do
      before { stub(Dude::Local::Resolver).path_of('wren') { local } }

      it 'is the local path of the resolver' do
        expect(sut.path).to eq local
      end
    end

    context 'when the caller has no row' do
      let(:roster) { {} }

      it 'is nil' do
        expect(sut.path).to be_nil
      end
    end
  end
end
