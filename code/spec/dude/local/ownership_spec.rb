require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/ownership'

describe Dude::Local::Ownership do
  include RR::DSL

  let(:sut) { described_class.new(resolver) }
  let(:resolver) { Object.new }
  let(:registry) { Object.new }
  let(:folder) { Object.new }
  let(:location) { Object.new }
  let(:home) { '/fixture/shared' }
  let(:located) { "#{home}/CLAUDE.local.md" }
  let(:name) { 'p' }
  let(:fork) { nil }
  let(:folder_path) { home }
  let(:others) { [] }
  let(:don_local) { nil }

  before do
    stub(resolver).located { located }
    stub(resolver).home { home }
    stub(resolver).name { name }
    stub(resolver).fork { fork }
    stub(resolver).don_local { don_local }
    stub(Dude::Transcript::SiloRegistry).new { registry }
    stub(registry).load
    stub(Dude::Local::Location).new(home) { location }
    stub(location).real { |path| path }
    stub(Dude::Local::Folder).new(name, registry) { folder }
    stub(folder).path { folder_path }
    stub(folder).other_paths { others }
  end

  describe '#path' do
    context 'when the located file is the folder file of the session' do
      it 'takes the located file' do
        expect(sut.path).to eq(located)
      end
    end

    context 'when another listed silo has the same folder' do
      let(:others) { [located] }

      it 'takes the located file' do
        expect(sut.path).to eq(located)
      end
    end

    context 'when the located file is the folder file of another silo' do
      let(:folder_path) { '/fixture/own' }
      let(:others) { [located] }

      it 'takes nothing' do
        expect(sut.path).to be_nil
      end
    end

    context 'when the session is a fork of the silo that owns the file' do
      let(:name) { 'x ⑂ moss' }
      let(:fork) { 'moss' }
      let(:others) { [located] }

      it 'takes nothing' do
        expect(sut.path).to be_nil
      end
    end

    context 'when the session is a fork with its own local' do
      let(:name) { 'wren ⑂ moss' }
      let(:fork) { 'moss' }
      let(:folder_path) { '/fixture/wren' }
      let(:located) { '/fixture/wren/CLAUDE.local.moss.md' }
      let(:others) { ['/fixture/wren/CLAUDE.local.md'] }

      it 'takes the fork local' do
        expect(sut.path).to eq(located)
      end
    end

    context 'when an unlisted session gets the don local' do
      let(:name) { 'kd' }
      let(:folder_path) { nil }
      let(:don_local) { located }

      it 'takes nothing' do
        expect(sut.path).to be_nil
      end
    end

    context 'when the session is not in silos.json and has its cwd local' do
      let(:folder_path) { nil }

      it 'takes the located file' do
        expect(sut.path).to eq(located)
      end
    end

    context 'when nothing is located' do
      let(:located) { nil }

      it 'takes nothing' do
        expect(sut.path).to be_nil
      end
    end
  end
end
