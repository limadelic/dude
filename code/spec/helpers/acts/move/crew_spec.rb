require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/crew'

describe Dude::Helpers::Acts::Crew do
  include RR::DSL

  let(:sut) { described_class.new(:old, kit) }
  let(:kit) { Object.new }
  let(:family) { Object.new }
  let(:wren) { Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig') }
  let(:dew) { Dude::Helpers::MoveTarget.new('dew', 'd1', 'fig') }
  let(:pine) { Dude::Helpers::MoveTarget.new('pine', 'w1', 'fig') }

  before do
    stub(kit).family('plum', :old) { family }
    stub(kit).registry { :new }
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
    let(:refusal) { raise_error(an_object_having_attributes(clash)) }

    before do
      stub(kit).aside(:old) { [%w[wren wren1]] }
      mock(kit).free!([wren], 'wren1', :old)
    end

    it 'refuses the name that the takeover gives' do
      expect { sut.free!([wren], 'wren1') }.to refusal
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
      mock(kit).unfork('wren', 'pine', 'plum', :old)
      mock(kit).rehome('pine', 'plum', :new)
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
