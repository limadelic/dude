require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/shape'

describe Dude::Dudes::Roster::Shape do
  let(:sut) { described_class.new(data) }

  describe 'with the silos key' do
    let(:data) { { 'silos' => { 'oak' => {} }, 'doms' => {} } }

    it('keeps the rows under silos') { expect(sut.call).to eq(data) }
  end

  describe 'with the dudes key' do
    let(:data) { { 'dudes' => { 'oak' => {} }, 'doms' => {} } }
    let(:rows) { { 'silos' => { 'oak' => {} }, 'doms' => {} } }

    it('gives the rows under silos') { expect(sut.call).to eq(rows) }
  end

  describe 'with a list' do
    let(:data) { [1] }

    it('keeps the list') { expect(sut.call).to eq([1]) }
  end
end
