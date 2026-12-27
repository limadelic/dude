require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/birth/kit'

describe Dude::Dudes::Birth::Kit do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
  let(:registry) { Object.new }
  let(:role) { Object.new }

  describe '#choice' do
    let(:agents) { Object.new }
    let(:rows) { [{ 'name' => 'robin' }] }
    let(:dom) { { 'name' => 'fig' } }

    before do
      stub(Dude::Loops::Agents).new { agents }
      stub(agents).rows('--all') { rows }
      stub(Dude::Dudes::Choice).new(registry, rows, dom, '/fig') { role }
    end

    it 'knows the live rows, the dom and the folder' do
      expect(sut.choice(dom, '/fig')).to be(role)
    end
  end

  describe '#spare' do
    before do
      stub(Dude::Dudes::Aside).free_name('robin', registry, []) { 'robin1' }
    end

    it('is the free name') { expect(sut.spare('robin')).to eq('robin1') }
  end

  describe '#home' do
    before { stub(Dude::Dudes::Home).new('/fig', 'fig', 'robin') { role } }

    it 'is the home of the name in the dom' do
      expect(sut.home('/fig', 'fig', 'robin')).to be(role)
    end
  end

  describe '#jobs' do
    before { stub(Dude::Dudes::Birth::Jobs).new('robin') { role } }

    it('are the jobs of the name') { expect(sut.jobs('robin')).to be(role) }
  end

  describe '#written?' do
    before do
      stub(Dude::Dudes::Birth::TranscriptWait).new('r1') { role }
      stub(role).call { false }
    end

    it('waits for the transcript') { expect(sut.written?('r1')).to be(false) }
  end

  describe '#place' do
    let(:sorter) { Object.new }
    let(:steps) { [] }

    before do
      stub(Dude::Dom::Jobs::Move).new('fig', 'robin') { role }
      stub(Dude::Dom::Jobs::Sort).new('fig') { sorter }
      stub(role).call { steps << :move }
      stub(sorter).call { steps << :sort }
      sut.place('fig', 'robin')
    end

    it('moves, then sorts the dom') { expect(steps).to eq(%i[move sort]) }
  end
end
