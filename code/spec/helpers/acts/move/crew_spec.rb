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
  let(:steps) { [] }

  before do
    stub(kit).family('plum', :old) { family }
    stub(kit).sort { |dom| steps << [:sort, dom] }
    stub(kit).registry { :new }
  end

  describe '#move' do
    let(:set) { [wren, dew] }

    before do
      stub(family).move { |dude| steps << dude.name if dude.dom == 'fig' }
      sut.move(set, 'plum')
    end

    it 'moves each dude in the order of the list, then sorts the dom once' do
      expect(steps).to eq(['wren', 'dew', [:sort, 'plum']])
    end

    context 'when the set is empty' do
      let(:set) { [] }

      it('sorts nothing') { expect(steps).to eq([]) }
    end

    context 'when the dude is in the dom already' do
      let(:set) { [Dude::Helpers::MoveTarget.new('wren', 'w1', 'plum')] }

      it('sorts nothing') { expect(steps).to eq([]) }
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
      stub(family).check { |dude| steps << dude.name }
      sut.check([wren, dew], 'plum')
    end

    it('checks each dude') { expect(steps).to eq(%w[wren dew]) }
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
