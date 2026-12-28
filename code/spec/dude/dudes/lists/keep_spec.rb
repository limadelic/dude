require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/keep'

module Dude
  module Dudes
    module Lists
      describe Keep do
        let(:sut) { described_class.new([pine, owned]) }
        let(:pine) { Object.new }
        let(:owned) { Object.new }
        let(:kent) { Object.new }
        let(:dash) { Object.new }

        before do
          stub(pine).call('pine.kent', 'pine') { true }
          stub(pine).call('pine.kent', 'oak') { true }
          stub(owned).call('pine.kent', 'pine') { true }
          stub(owned).call('pine.kent', 'oak') { false }
          stub(kent).call('pine.kent', 'pine') { true }
          stub(dash).call('pine.kent', 'pine') { false }
        end

        describe '#call' do
          it 'keeps a row that passes every predicate' do
            expect(sut.call('pine.kent', 'pine')).to be true
          end

          it 'leaves out a row that one predicate rejects' do
            expect(sut.call('pine.kent', 'oak')).to be false
          end

          it 'keeps a row when there are no predicates' do
            expect(described_class.new([]).call('oak', 'oak')).to be true
          end
        end

        describe '#without' do
          let(:both) { sut.without(kent).without(dash) }

          it 'leaves out a row that the excluded predicate keeps' do
            expect(sut.without(kent).call('pine.kent', 'pine')).to be false
          end

          it 'keeps a row that the excluded predicate rejects' do
            expect(sut.without(dash).call('pine.kent', 'pine')).to be true
          end

          let(:kept) { sut.without(kent).with(pine) }

          it 'keeps the excluded rule when a predicate is added' do
            expect(kept.call('pine.kent', 'pine')).to be false
          end

          it 'keeps every excluded rule when another is left out' do
            expect(both.call('pine.kent', 'pine')).to be false
          end

          it 'leaves out a row that a base predicate rejects' do
            expect(sut.without(dash).call('pine.kent', 'oak')).to be false
          end
        end

        describe '#with' do
          let(:sut) { described_class.new([pine]) }

          it 'keeps a row that passes the added predicate' do
            expect(sut.with(kent).call('pine.kent', 'pine')).to be true
          end

          it 'leaves out a row that the added predicate rejects' do
            expect(sut.with(dash).call('pine.kent', 'pine')).to be false
          end
        end
      end
    end
  end
end
