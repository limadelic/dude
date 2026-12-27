require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/crew'

describe Dude::Helpers::Acts::Crew do
  include RR::DSL

  let(:sut) { described_class.new(:old, kit) }
  let(:kit) { Object.new }
  let(:family) { Object.new }
  let(:store) { Object.new }
  let(:wren) { Dude::Helpers::Target::MoveTarget.new('wren', 'w1', 'fig') }
  let(:dew) { Dude::Helpers::Target::MoveTarget.new('dew', 'd1', 'fig') }
  let(:pine) { Dude::Helpers::Target::MoveTarget.new('pine', 'w1', 'fig') }

  before do
    stub(kit).family('plum', :old) { family }
    stub(kit).store(:old) { store }
  end

  describe '#known?' do
    context 'when the dom is known' do
      before { mock(store).known?('plum') { true } }

      it('is true') { expect(sut.known?('plum')).to be(true) }
    end

    context 'when the dom is not known' do
      before { mock(store).known?('plum') { false } }

      it('is false') { expect(sut.known?('plum')).to be(false) }
    end
  end

  describe '#open!' do
    before { mock(store).open!('plum') }

    it('opens the dom') { sut.open!('plum') }
  end

  describe '#dudes' do
    before { mock(kit).dudes(:old) { [wren] } }

    it('gives the dudes of the words') { expect(sut.dudes).to eq([wren]) }
  end

  describe '#move' do
    context 'when the dudes are in another dom' do
      before do
        mock(family).move(wren) { true }.ordered
        mock(family).move(dew) { true }.ordered
        mock(kit).sort('plum').ordered
      end

      it 'moves each dude in the order of the list, then sorts the dom once' do
        sut.move([wren, dew], 'plum')
      end
    end

    context 'when one dude moves' do
      before do
        mock(family).move(wren) { true }
        mock(kit).sort('plum')
      end

      it('sorts the dom after one dude') { sut.move([wren], 'plum') }
    end

    context 'when the set is empty' do
      before { dont_allow(kit).sort }

      it('sorts nothing') { sut.move([], 'plum') }
    end

    context 'when the dude is in the dom already' do
      before do
        mock(family).move(wren) { nil }
        dont_allow(kit).sort
      end

      it('sorts nothing') { sut.move([wren], 'plum') }
    end
  end

  describe '#free!' do
    let(:clash) { { class: Dude::Refusal, message: text, status: 1 } }
    let(:text) { 'failed: wren1 is there already' }
    let(:error) { raise_error(an_object_having_attributes(clash)) }
    let(:refusal) { error.and output('').to_stdout }
    let(:aside) { [%w[wren wren1]] }

    before do
      stub(kit).aside(:old) { aside }
      mock(kit).free!([wren], 'wren1', :old)
      dont_allow(kit).takeover
      dont_allow(kit).rename
      dont_allow(kit).unfork
      dont_allow(kit).rehome
      dont_allow(kit).sort
      dont_allow(family).move
    end

    it 'refuses the name that the takeover gives, with no print or write' do
      expect { sut.free!([wren], 'wren1') }.to refusal
    end

    context 'when the name is free' do
      let(:aside) { [] }

      it('passes') { expect { sut.free!([wren], 'wren1') }.not_to raise_error }
    end
  end

  describe '#rename' do
    before { mock(kit).rename([wren], 'pine', :old) { :done } }

    it('prints nothing') do
      expect { sut.rename([wren], 'pine') }.not_to output.to_stdout
    end
  end

  describe '#check' do
    before do
      mock(family).check(wren).ordered
      mock(family).check(dew).ordered
    end

    it('checks each dude') { sut.check([wren, dew], 'plum') }
  end

  describe '#rehome' do
    before do
      mock(kit).unfork('wren', 'pine', 'plum', :old).ordered
      mock(kit).registry { :new }.ordered
      mock(kit).rehome('pine', 'plum', :new).ordered
    end

    it 'gives the dude its new name and reads the roster after the rename' do
      expect(sut.rehome(wren, 'pine', 'plum')).to eq(pine)
    end

    context 'when it moves after the rename' do
      before do
        mock(kit).family('plum', :new) { family }
        mock(family).move(pine)
      end

      it 'moves the new name with the new roster' do
        sut.move([sut.rehome(wren, 'pine', 'plum')], 'plum')
      end
    end
  end
end
