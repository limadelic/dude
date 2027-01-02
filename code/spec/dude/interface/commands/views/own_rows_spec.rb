require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/views/own_rows'

module Dude
  module Interface
    module Commands
      module Views
        describe OwnRows do
          let(:rows) do
            [['ash.wren', '1h'], ['bay.reed', '2h'], ['ash.wren', '3h']]
          end
          let(:sut) { described_class.new(owner, rows) }
          let(:bay) do
            'nag 2 belongs to bay.reed, only bay.reed or the human cuts it'
          end
          let(:ash) do
            'nag 1 belongs to ash.wren, only ash.wren or the human cuts it'
          end

          context 'with no owner' do
            let(:owner) { nil }

            it('numbers every row') { expect(sut.numbers).to eq([1, 2, 3]) }

            it('never refuses') do
              expect { sut.check([2]) }.not_to raise_error
            end
          end

          context 'with an owner that has rows' do
            let(:owner) { 'ash.wren' }

            it('numbers its own rows') { expect(sut.numbers).to eq([1, 3]) }

            it('never refuses its own') do
              expect { sut.check([3, 1]) }.not_to raise_error
            end

            it('refuses another dude') do
              expect { sut.check([2]) }.to raise_error(Refusal, bay)
            end

            it('refuses the first of several') do
              expect { sut.check([2, 1]) }.to raise_error(Refusal, bay)
            end

            it('leaves a number with no row') do
              expect { sut.check([9, 0, -1, 'x']) }.not_to raise_error
            end
          end

          context 'with an owner that has no row' do
            let(:owner) { 'moss.pike' }

            it('numbers every row') { expect(sut.numbers).to eq([1, 2, 3]) }

            it('refuses the first row') do
              expect { sut.check([1]) }.to raise_error(Refusal, ash)
            end
          end

          context 'with no rows' do
            let(:owner) { 'ash.wren' }
            let(:rows) { [] }

            it('numbers nothing') { expect(sut.numbers).to eq([]) }

            it('never refuses') do
              expect { sut.check([1]) }.not_to raise_error
            end
          end
        end
      end
    end
  end
end
