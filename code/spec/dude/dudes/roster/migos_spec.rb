require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/roster/migos'

module Dude
  module Dudes
    describe Roster::Migos do
      let(:rows) do
        { 'otter' => { 'migos' => %w[oak fig] }, 'fig' => { 'id' => 'f1' } }
      end
      let(:migos) { rows['otter']['migos'] }
      let(:sut) { described_class.new(rows) }

      context 'when a name is dropped' do
        before { sut.drop('fig') }

        it('takes it out of the list') { expect(migos).to eq(%w[oak]) }
        it('takes out its row') { expect(rows).not_to have_key('fig') }
      end

      context 'when a name is swapped' do
        before { sut.swap('oak' => 'bark') }

        it('renames it in the list') { expect(migos).to eq(%w[bark fig]) }
      end
    end
  end
end
