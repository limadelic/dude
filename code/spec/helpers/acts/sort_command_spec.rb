require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/acts/sort_command'
require_relative '../../examples/usage_examples'

describe Dude::Helpers::Acts::SortCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[ls sort] }
  let(:registry) { Object.new }
  let(:targets) { Object.new }
  let(:sorter) { Object.new }
  let(:calls) { [] }
  let(:dudes) do
    [
      Dude::Helpers::Target::MoveTarget.new('wren', 'w1', 'fig'),
      Dude::Helpers::Target::MoveTarget.new('dew', 'd1', 'fig')
    ]
  end

  before do
    stub(Dude::Helpers::Target::Targets).new(words, registry) { targets }
    stub(targets).call { dudes }
    stub(Dude::Dom::Jobs::Sort).new { |dom| calls << [:sort, dom] && sorter }
    stub(sorter).call
  end

  describe '#call' do
    context 'when sort has no filter' do
      let(:words) { %w[sort] }

      it_behaves_like 'the usage'
    end

    it 'sorts the dom of the dudes once' do
      sut.call
      expect(calls).to eq([[:sort, 'fig']])
    end

    context 'when the set has dudes of two doms' do
      let(:dudes) do
        [
          Dude::Helpers::Target::MoveTarget.new('wren', 'w1', 'fig'),
          Dude::Helpers::Target::MoveTarget.new('heron', 'h1', 'plum')
        ]
      end

      it 'sorts each dom of the set' do
        sut.call
        expect(calls).to eq([[:sort, 'fig'], [:sort, 'plum']])
      end
    end

    context 'when a dude has no dom' do
      let(:dudes) do
        [
          Dude::Helpers::Target::MoveTarget.new('wren', 'w1', nil),
          Dude::Helpers::Target::MoveTarget.new('dew', 'd1', 'fig')
        ]
      end

      it 'sorts only the dom of the other dude' do
        sut.call
        expect(calls).to eq([[:sort, 'fig']])
      end
    end

    context 'when the set is empty' do
      let(:dudes) { [] }

      it 'sorts nothing' do
        sut.call
        expect(calls).to eq([])
      end
    end
  end
end
