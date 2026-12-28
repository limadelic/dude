require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/shape'

module Dude
  module Dudes
    class Roster
      describe Shape do
        let(:sut) { described_class.new(data) }

        describe 'with the old silos key' do
          let(:data) { { 'silos' => { 'oak' => {} }, 'doms' => {} } }
          let(:rows) { { 'dudes' => { 'oak' => {} }, 'doms' => {} } }

          it('gives the rows under dudes') { expect(sut.call).to eq(rows) }
        end

        describe 'with the dudes key' do
          let(:data) { { 'dudes' => { 'oak' => {} }, 'doms' => {} } }

          it('keeps the rows under dudes') { expect(sut.call).to eq(data) }
        end

        describe 'with neither key' do
          let(:data) { { 'doms' => {} } }

          it('keeps the roster as it is') { expect(sut.call).to eq(data) }
        end

        describe 'with a list' do
          let(:data) { [1] }

          it('keeps the list') { expect(sut.call).to eq([1]) }
        end
      end
    end
  end
end
