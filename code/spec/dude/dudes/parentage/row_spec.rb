require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/parentage'
require_relative '../../../examples/parentage_roster'

module Dude
  module Dudes
    describe Parentage do
      include_context 'with the roster of the dudes'

      let(:sut) { described_class.new(roster) }

      describe '.row' do
        let(:row) { described_class.row('a ⑂ b ⑂ c', 'x') }
        let(:expected) { { 'id' => 'x', 'parent' => 'a', 'fork' => 'b ⑂ c' } }

        it('keeps the whole fork name') { expect(row).to eq(expected) }
      end

      describe '#dom' do
        let(:roster) do
          super().merge(
            'oak' => { 'dom' => 'plum', 'type' => 'core' },
            'oak ⑂ fig' => { 'parent' => 'oak', 'fork' => 'fig' },
            'oak ⑂ elm' => {
              'parent' => 'oak', 'fork' => 'elm', 'dom' => 'elm'
            }
          )
        end

        it('takes the parent dom') do
          expect(sut.dom('oak ⑂ fig')).to eq('plum')
        end
        it('keeps its own dom') { expect(sut.dom('oak ⑂ elm')).to eq('elm') }
        it('gives no dom for an unknown name') do
          expect(sut.dom('zed')).to be_nil
        end

        context 'with the parent in the scratch folder' do
          let(:roster) do
            { 'oak ⑂ fir' => { 'parent' => 'oak', 'fork' => 'fir' } }
          end
          let(:trash) { Object.new }

          before do
            stub(Moves::Trash::Rows).new { trash }
            stub(trash).row('oak') { { 'dom' => 'plum' } }
          end

          it('takes the dom of the parent there') do
            expect(sut.dom('oak ⑂ fir')).to eq('plum')
          end
        end
      end

      describe '#row_of' do
        let(:trash) { Object.new }

        before do
          stub(Moves::Trash::Rows).new { trash }
          stub(trash).row('fig') { { 'dom' => 'fig' } }
        end

        let(:parent_row) { sut.row_of('oak') }
        let(:row) { sut.row_of('fig') }

        let(:oak) { roster['oak'] }
        let(:fig) { { 'dom' => 'fig' } }

        it('gives the roster row of a parent') { expect(parent_row).to eq(oak) }
        it('gives the trash row of a removed parent') { expect(row).to eq(fig) }
      end
    end
  end
end
