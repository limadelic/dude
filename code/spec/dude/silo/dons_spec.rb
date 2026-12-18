require_relative '../../spec_helper'
require_relative '../../../lib/dude/silo/dons'

describe Dude::Silo::Dons do
  let(:sut) { described_class.new(Object.new) }
  let(:roster) do
    {
      'alpha.one' => { 'dom' => 'alpha', 'type' => 'core' },
      'alpha.one ⑂ live' => { 'dom' => 'alpha', 'parent' => 'alpha.one' },
      'alpha.one ⑂ gone' => { 'dom' => 'alpha', 'parent' => 'alpha.one' }
    }
  end
  let(:rows) { [{ 'name' => 'alpha.one ⑂ live' }] }

  describe '#without_gone' do
    it 'keeps the core silos' do
      expect(sut.without_gone(roster, rows)).to include('alpha.one')
    end

    it 'keeps the live forks by full name' do
      expect(sut.without_gone(roster, rows)).to include('alpha.one ⑂ live')
    end

    it 'drops the gone forks by full name' do
      expect(sut.without_gone(roster, rows).keys).to eq(
        ['alpha.one', 'alpha.one ⑂ live']
      )
    end
  end
end
