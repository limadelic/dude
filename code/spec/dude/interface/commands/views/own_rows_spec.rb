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
            'nag 2 belongs to bay.reed, cut your own with: dude nags off'
          end
          let(:ash) do
            'nag 1 belongs to ash.wren, only ash.wren or the human cuts it'
          end

          def check(numbers) = sut.check(numbers)

          context 'with no owner' do
            let(:owner) { nil }

            it('numbers every row') { expect(sut.numbers).to eq([1, 2, 3]) }

            it('never refuses') { expect { sut.check([2]) }.not_to raise_error }
          end

          context 'with an owner that has rows' do
            let(:owner) { 'ash.wren' }
            let(:refusal) { raise_error(Refusal, bay) }
            let(:stray) { [9, 0, -1, 'x'] }
            let(:stop) { raise_error }

            it('numbers its own rows') { expect(sut.numbers).to eq([1, 3]) }

            it('never refuses its own') { expect { check([3, 1]) }.not_to stop }
            it('refuses another dude') { expect { check([2]) }.to refusal }
            it('names the first of two') { expect { check([2, 1]) }.to refusal }
            it('skips unknown numbers') { expect { check(stray) }.not_to stop }
          end

          context 'with an owner that has no row' do
            let(:owner) { 'moss.pike' }
            let(:refusal) { raise_error(Refusal, ash) }

            it('numbers nothing') { expect(sut.numbers).to eq([]) }
            it('refuses the first row') { expect { check([1]) }.to refusal }
          end

          context 'with no rows' do
            let(:owner) { 'ash.wren' }
            let(:rows) { [] }

            it('numbers nothing') { expect(sut.numbers).to eq([]) }

            it('never refuses') { expect { sut.check([1]) }.not_to raise_error }
          end
        end
      end
    end
  end
end
