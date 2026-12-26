require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dom/jobs/rank'

describe Dude::Dom::Jobs::Rank do
  let(:sut) { described_class }
  let(:don) { 'el' }
  let(:earlier) { '2026-10-01T00:00:00.000Z' }
  let(:created) { '2026-11-01T00:00:00.000Z' }
  let(:later) { '2026-11-02T00:00:00.000Z' }

  def order(rows)
    rows.sort_by { |name, at| sut.of(name, don, created_at: at) }
  end

  describe 'don' do
    it 'puts a row with the don prefix before the others' do
      expect(order([['zoo.a'], ['el.k']])).to eq([['el.k'], ['zoo.a']])
    end
  end

  describe 'don that starts a longer name' do
    let(:don) { 'fig' }

    it 'does not rank a name that only starts with the don' do
      expect(order([['figaro'], ['dog.x']])).to eq([['dog.x'], ['figaro']])
    end
  end

  describe 'dom with no don' do
    let(:don) { nil }

    it 'sorts the rows by name' do
      expect(order([['zoo.b'], ['zoo.a']])).to eq([['zoo.a'], ['zoo.b']])
    end
  end

  describe 'case' do
    it 'puts capitals before small letters' do
      expect(order([['zoo.a'], ['zoo.B']])).to eq([['zoo.B'], ['zoo.a']])
    end
  end

  describe 'fork' do
    it 'puts a fork right after its parent and before its children' do
      rows = [['x.z'], ['x ⑂ y'], ['x']]
      expect(order(rows)).to eq([['x'], ['x ⑂ y'], ['x.z']])
    end
  end

  describe 'nameless' do
    it 'puts a nameless row after the named rows, by created_at' do
      rows = [[nil, later], ['zoo.a', created], [nil, earlier]]
      expect(order(rows))
        .to eq([['zoo.a', created], [nil, earlier], [nil, later]])
    end
  end
end
