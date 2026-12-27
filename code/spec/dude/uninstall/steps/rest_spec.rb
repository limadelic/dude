require_relative '../../../spec_helper'
require 'dude/uninstall/steps/rest'

describe Dude::Uninstall::Steps::Rest do
  include RR::DSL

  let(:sut) { described_class.new('/h', files, dirs) }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:exist) { true }

  before { stub(dirs).exist?('/h/dude') { exist } }

  describe '#run' do
    let(:found) { %w[restart notes.txt bars off off/x] }
    let(:notes) { [] }
    let(:rest) { sut.run(notes) }

    before do
      stub(dirs)
        .glob('**/*', File::FNM_DOTMATCH, base: '/h/dude') { found }
      stub(files).file? { %w[/h/dude/bars /h/dude/off].none?(_1) }
    end

    it 'names each file but the parked ones, in order' do
      expect(rest).to eq(%w[dude/notes.txt dude/restart])
    end

    context 'with a file that has a note' do
      let(:notes) { ['dude/notes.txt', 'dude/restart (cannot move)'] }

      it('names it no more') { expect(rest).to eq([]) }
    end

    context 'with a note of a longer name' do
      let(:notes) { ['dude/restart.old (cannot move)'] }

      it('names both') { expect(rest).to include('dude/restart') }
    end

    context 'with no folder' do
      let(:exist) { false }

      it('names nothing') { expect(rest).to eq([]) }
    end
  end

  describe '#tidy' do
    let(:link) { false }
    let(:empty) { true }
    let(:removed) { [] }

    before do
      stub(files).symlink?('/h/dude') { link }
      stub(dirs).empty?('/h/dude') { empty }
      stub(dirs).rmdir { removed << _1 }
      sut.tidy
    end

    it('removes an empty folder') { expect(removed).to eq(['/h/dude']) }

    context 'with a file in it' do
      let(:empty) { false }

      it('keeps it') { expect(removed).to eq([]) }
    end

    context 'with a link' do
      let(:link) { true }

      it('keeps it') { expect(removed).to eq([]) }
    end

    context 'with no folder' do
      let(:exist) { false }

      it('removes nothing') { expect(removed).to eq([]) }
    end
  end
end
