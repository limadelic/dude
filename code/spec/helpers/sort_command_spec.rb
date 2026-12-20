require_relative '../spec_helper'
require_relative '../../lib/dude/helpers/sort_command'

describe Dude::Helpers::SortCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[silos sort] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:sorter) { Object.new }
  let(:calls) { [] }
  let(:silos) do
    [
      Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig'),
      Dude::Helpers::MoveTarget.new('dew', 'd1', 'fig')
    ]
  end

  before do
    stub(Dude::Helpers::Targets).new(words, registry) { targets }
    stub(targets).call { silos }
    stub(Dude::Dom::Sort).new { |dom| calls << [:sort, dom] && sorter }
    stub(sorter).call
  end

  describe '#call' do
    it 'sorts the dom of the silos once' do
      sut.call
      expect(calls).to eq([[:sort, 'fig']])
    end

    context 'when the set has silos of two doms' do
      let(:silos) do
        [
          Dude::Helpers::MoveTarget.new('wren', 'w1', 'fig'),
          Dude::Helpers::MoveTarget.new('heron', 'h1', 'plum')
        ]
      end

      it 'sorts each dom of the set' do
        sut.call
        expect(calls).to eq([[:sort, 'fig'], [:sort, 'plum']])
      end
    end

    context 'when a silo has no dom' do
      let(:silos) do
        [
          Dude::Helpers::MoveTarget.new('wren', 'w1', nil),
          Dude::Helpers::MoveTarget.new('dew', 'd1', 'fig')
        ]
      end

      it 'sorts only the dom of the other silo' do
        sut.call
        expect(calls).to eq([[:sort, 'fig']])
      end
    end

    context 'when the set is empty' do
      let(:silos) { [] }

      it 'sorts nothing' do
        sut.call
        expect(calls).to eq([])
      end
    end
  end
end
