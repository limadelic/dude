require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/lists/keep'

describe Dude::Dudes::Lists::Keep do
  let(:sut) { described_class.new(predicates) }
  let(:predicates) { [pine, owned] }
  let(:pine) { ->(name, _owner) { name.start_with?('pine') } }
  let(:owned) { ->(_name, owner) { owner == 'pine' } }
  let(:kent) { ->(name, _owner) { name == 'pine.kent' } }
  let(:dash) { ->(name, _owner) { name == 'pine.dash' } }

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
    it 'leaves out a row that the excluded predicate keeps' do
      expect(sut.without(kent).call('pine.kent', 'pine')).to be false
    end

    it 'keeps a row that the excluded predicate rejects' do
      expect(sut.without(dash).call('pine.kent', 'pine')).to be true
    end

    it 'keeps the excluded rule when a predicate is added' do
      expect(sut.without(kent).with(dash).call('pine.kent', 'pine')).to be false
    end
  end

  describe '#with' do
    let(:predicates) { [pine] }

    it 'keeps a row that passes the added predicate' do
      expect(sut.with(kent).call('pine.kent', 'pine')).to be true
    end

    it 'leaves out a row that the added predicate rejects' do
      expect(sut.with(dash).call('pine.kent', 'pine')).to be false
    end
  end
end
