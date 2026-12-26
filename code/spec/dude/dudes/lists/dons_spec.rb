require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/dons'

describe Dude::Dudes::Lists::Dons do
  include RR::DSL

  let(:sut) do
    described_class.new(Object.new, parked, Dude::Dudes::Parentage.new(roster))
  end
  let(:parked) { Object.new }
  let(:parked_rows) { {} }

  before { stub(parked).read { parked_rows } }

  let(:roster) do
    {
      'alpha.one' => { 'dom' => 'alpha', 'type' => 'core' },
      'alpha.one ⑂ live' => {
        'dom' => 'alpha', 'parent' => 'alpha.one', 'fork' => 'live'
      },
      'alpha.one ⑂ gone' => {
        'dom' => 'alpha', 'parent' => 'alpha.one', 'fork' => 'gone'
      }
    }
  end
  let(:rows) { [{ 'name' => 'alpha.one ⑂ live' }] }

  describe '#gone?' do
    it 'is false for a core dude' do
      expect(sut.gone?(roster, 'alpha.one', rows)).to be false
    end

    it 'is false for a live fork by full name' do
      expect(sut.gone?(roster, 'alpha.one ⑂ live', rows)).to be false
    end

    it 'is false for a fork name that is not in the roster' do
      expect(sut.gone?(roster, 'alpha.one ⑂ missing', rows)).to be false
    end

    it 'is true for a gone fork by full name' do
      expect(sut.gone?(roster, 'alpha.one ⑂ gone', rows)).to be true
    end

    context 'when the gone fork is off' do
      let(:parked_rows) { { 'alpha.one ⑂ gone' => { 'id' => 'g1' } } }

      it 'is false' do
        expect(sut.gone?(roster, 'alpha.one ⑂ gone', rows)).to be false
      end
    end
  end
end
