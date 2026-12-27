require_relative '../../../spec_helper'
require 'dude/uninstall/steps/rest'
require 'dude/uninstall/mover'

describe Dude::Uninstall::Steps::Rest do
  include RR::DSL

  let(:sut) { described_class.new('/h', files, dirs) }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:exist) { true }

  before { stub(dirs).exist?('/h/dude') { exist } }

  describe '#run' do
    let(:found) { %w[restart roster.json settings.json notes.txt] + parked }
    let(:parked) { %w[off.json off off/x bars bars/mine.json] }
    let(:stay) do
      %w[
        dude/bars/mine.json dude/notes.txt dude/off.json
        dude/restart dude/roster.json dude/settings.json
      ]
    end
    let(:notes) { [] }
    let(:rest) { sut.run(notes) }

    before do
      stub(dirs)
        .glob('**/*', File::FNM_DOTMATCH, base: '/h/dude') { found }
      stub(files).file? { %w[/h/dude/bars /h/dude/off].none?(_1) }
      dont_allow(Dude::Uninstall::Mover).move
    end

    it 'names each file but the parked ones, in order' do
      expect(rest).to eq(stay)
    end

    context 'with a file that has a note' do
      let(:found) { %w[restart notes.txt] }
      let(:notes) { ['dude/notes.txt', 'dude/restart (cannot move)'] }

      it('names it no more') { expect(rest).to eq([]) }
    end

    context 'with a note of a longer name' do
      let(:notes) { ['dude/restart.old (cannot move)'] }

      it('names each file still') { expect(rest).to eq(stay) }
    end

    context 'with an empty folder' do
      let(:found) { [] }

      it('names nothing') { expect(rest).to eq([]) }
    end

    context 'with no folder' do
      let(:exist) { false }

      it('names nothing') { expect(rest).to eq([]) }
    end
  end

  describe '#tidy' do
    let(:link) { false }
    let(:empty) { true }

    before do
      stub(files).symlink?('/h/dude') { link }
      stub(dirs).empty?('/h/dude') { empty }
    end

    context 'with an empty folder' do
      before { mock(dirs).rmdir('/h/dude') }

      it('removes it') { sut.tidy }
    end

    context 'with what stays' do
      before { dont_allow(dirs).rmdir }

      context 'with a file in it' do
        let(:empty) { false }

        it('keeps it') { sut.tidy }
      end

      context 'with a link to an empty folder' do
        let(:link) { true }

        it('keeps the link') { sut.tidy }
      end

      context 'with no folder' do
        let(:exist) { false }

        it('removes nothing') { sut.tidy }
      end
    end
  end
end
