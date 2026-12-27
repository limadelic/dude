require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/caller_local'

describe Dude::Helpers::CallerLocal do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
  let(:registry) { Object.new }
  let(:parentage) { Object.new }
  let(:session) { Object.new }
  let(:roster) { { 'wren' => { 'type' => 'solo' } } }
  let(:local) { '/home/fig/.claude/silos/wren/CLAUDE.local.md' }

  before do
    stub(registry).roster { roster }
    stub(registry).parentage { parentage }
    stub(Dude::Local::Session).current { session }
    stub(session).name { 'wren' }
  end

  describe '#name' do
    it('is the name of the session') { expect(sut.name).to eq 'wren' }

    context 'when asked twice' do
      let(:names) { %w[wren tern] }

      before { stub(session).name { names.shift } }

      it('gives the same name each time') { expect(sut.name).to eq sut.name }
    end
  end

  describe '#dom' do
    before { stub(parentage).dom('wren') { 'fig' } }

    it('is the dom of the caller') { expect(sut.dom).to eq 'fig' }

    context 'when the caller is a fork' do
      before do
        stub(session).name { 'wren ⑂ tern' }
        stub(parentage).dom('wren ⑂ tern') { 'plum' }
      end

      it('is the dom of the fork') { expect(sut.dom).to eq 'plum' }
    end

    context 'when the parentage has no dom for the caller' do
      before { stub(parentage).dom('wren') { nil } }

      it('is nil') { expect(sut.dom).to be_nil }
    end
  end

  describe '#path' do
    context 'when the caller has a row' do
      before { stub(Dude::Local::Resolver).path_of('wren') { local } }

      it('is the local path of the resolver') { expect(sut.path).to eq local }
    end

    context 'when the caller has no row' do
      let(:roster) { {} }

      before { dont_allow(Dude::Local::Resolver).path_of }

      it('is nil') { expect(sut.path).to be_nil }
    end
  end
end
