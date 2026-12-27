require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/aside'

describe Dude::Dudes::Aside::Kit do
  include RR::DSL

  let(:sut) { described_class.new(registry) }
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
    before do
      stub(Dude::Dudes::Birth::NameTaken).new('fig', registry, []) { helper }
      stub(helper).call { true }
    end

    it('asks for the name') { expect(sut.taken?('fig', [])).to be(true) }
  end

  describe '#there?' do
    before { stub(File).exist?('/fig') { true } }

    it('asks for the path') { expect(sut.there?('/fig')).to be(true) }
  end

  describe '#move' do
    let(:dudes) { [described_class::Named.new('dude')] }

    before do
      stub(Dude::Dudes::Moves::Rename).new(dudes, 'fig', registry) { helper }
      stub(helper).shared_home? { true }
      mock(helper).call
    end

    it 'renames him and tells if the home is shared' do
      expect(sut.move('dude', 'fig')).to be(true)
    end
  end

  describe '#mark_was' do
    before do
      stub(Dude::Dudes::Roster).new { helper }
      stub(helper).mark_was('fig', 'dude') { 'fig' }
    end

    it 'writes the old name' do
      expect(sut.mark_was('fig', 'dude')).to eq('fig')
    end
  end
end
