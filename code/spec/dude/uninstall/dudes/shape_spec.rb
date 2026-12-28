require_relative '../../../spec_helper'
require 'dude/uninstall/dudes'

describe Dude::Uninstall::Dudes::Shape do
  include RR::DSL

  let(:sut) { described_class.new(files, texts) }
  let(:files) { Object.new }
  let(:texts) { Object.new }
  let(:text) { Object.new }
  let(:name) { 'ann' }
  let(:home) { "/h/.claude/dudes/#{name}" }
  let(:rows) { { 'ann' => { 'dom' => 'fig' } } }
  let(:link) { false }
  let(:folder) { true }
  let(:plain) { true }
  let(:reason) { sut.reason(name, home, rows) }

  before do
    stub(files).symlink?(home) { link }
    stub(files).directory?(home) { folder }
    stub(texts).new(home, name, 'fig') { text }
    stub(text).dude? { plain }
  end

  it('has no reason for the text of dude') { expect(reason).to be_nil }

  context 'with a fork that has no dom of its own' do
    let(:name) { 'ann ⑂ tern' }
    let(:rows) { super().merge(name => { 'parent' => 'ann' }) }

    it('takes the dom of its parent') { expect(reason).to be_nil }

    context 'with user lines' do
      let(:plain) { false }

      it('keeps it') { expect(reason).to eq('has your own text') }
    end
  end

  context 'with user text' do
    let(:plain) { false }

    it('keeps it') { expect(reason).to eq('has your own text') }
  end

  context 'with a file' do
    let(:folder) { false }

    it('keeps it') { expect(reason).to eq('not a folder') }
  end

  context 'with a link to a folder' do
    let(:link) { true }

    it('keeps it') { expect(reason).to eq('a link, not a folder') }

    context 'when it is broken or goes to a file' do
      let(:folder) { false }

      it('is a link first') { expect(reason).to eq('a link, not a folder') }
    end
  end

  context 'with an old silos home' do
    let(:home) { '/h/.claude/silos/ann' }

    it('keeps it') { expect(reason).to eq('not a .claude/dudes home') }

    context 'when it is a link' do
      let(:link) { true }

      it('is old first') { expect(reason).to eq('not a .claude/dudes home') }
    end
  end

  context 'with the home of another name' do
    let(:home) { '/h/.claude/dudes/bob' }

    it('keeps it') { expect(reason).to eq('not a .claude/dudes home') }
  end

  context 'with no home' do
    let(:home) { '' }

    it('says so') { expect(reason).to eq('no home in the roster') }
  end

  context 'with the real disk' do
    let(:sut) { described_class.new(Dude::Files) }
    let(:home) { '/no/such/.claude/dudes/ann' }

    before do
      mock(Dude::Files).symlink?(home) { false }
      mock(Dude::Files).directory?(home) { false }
    end

    it('finds no folder') { expect(reason).to eq('not a folder') }
  end

  context 'with the real text' do
    let(:sut) { described_class.new(files) }

    before { stub(Dude::Uninstall::OwnText).new(home, name, 'fig') { text } }

    it('reads it') { expect(reason).to be_nil }
  end
end
