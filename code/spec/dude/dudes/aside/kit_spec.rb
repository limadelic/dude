require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/aside'

describe Dude::Dudes::Aside::Kit do
  include RR::DSL

  let(:sut) { described_class.new(registry, settings:) }
  let(:settings) { Object.new }
  let(:registry) { Object.new }
  let(:helper) { Object.new }

  describe '#live' do
    before do
      stub(Dude::Loops::Agents).new { helper }
      stub(helper).rows('--all') { ['row'] }
    end

    it('gives every session') { expect(sut.live).to eq(['row']) }
  end

  describe '#taken?' do
    let(:live) { ['row'] }

    before do
      stub(Dude::Dudes::Birth::NameTaken).new('fig', registry, live) { helper }
      mock(helper).call { true }
    end

    it('asks for the name') { expect(sut.taken?('fig', live)).to be(true) }
  end

  describe '#there?' do
    before { mock(files).exist?('/fig') { true } }

    it('asks for the path') { expect(sut.there?('/fig')).to be(true) }
  end

  describe '#move' do
    let(:dudes) { [described_class::Named.new('dude')] }
    let(:move) { sut.move('dude', 'fig') }

    before do
      stub(Dude::Dudes::Moves::Rename).new(dudes, 'fig', registry, settings:) do
        helper
      end
      mock(helper).shared_home? { true }.ordered
      mock(helper).call.ordered
    end

    it('renames him, tells of a shared home') { expect(move).to be(true) }
  end

  describe '#home' do
    before do
      stub(Dude::Dudes::Moves::MvNames).removed_home('dude') { '/fig/dude' }
    end

    it('gives the removed home') { expect(sut.home('dude')).to eq('/fig/dude') }
  end

  describe '#retitle' do
    let(:mv) { Dude::Dudes::Moves::MvNames }

    before do
      mock(mv).new('/fig/dude', 'dude', 'fig') { helper }
      mock(helper).call
    end

    it('retitles the home') { sut.retitle('/fig/dude', 'dude', 'fig') }
  end

  describe '#mark_was' do
    let(:marked) { sut.mark_was('fig', 'dude') }

    before do
      stub(Dude::Dudes::Roster).new { helper }
      mock(helper).mark_was('fig', 'dude') { 'fig' }
    end

    it('writes the old name') { expect(marked).to eq('fig') }
  end
end
