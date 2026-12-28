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
  let(:dudes) do
    [
      Dude::Helpers::Target::MoveTarget.new('wren', 'w1', 'fig'),
      Dude::Helpers::Target::MoveTarget.new('dew', 'd1', 'fig')
    ]
  end

  before do
    stub(Dude::Helpers::Target::Targets).new(words, registry) { targets }
    stub(targets).call { dudes }
  end

  def run
    sut.call
  rescue SystemExit => e
    e
  end

  describe '#call' do
    context 'when sort has no filter' do
      let(:words) { %w[sort] }

      before { dont_allow(Dude::Dom::Jobs::Sort).new }

      it_behaves_like 'the usage'
    end

    context 'when the dudes are of one dom' do
      before do
        mock(Dude::Dom::Jobs::Sort).new('fig') { sorter }
        mock(sorter).call
        mock(terminal).puts('sorted: fig')
      end

      it('sorts the dom') { run }
    end

    context 'when the set has dudes of two doms' do
      let(:dudes) do
        [
          Dude::Helpers::Target::MoveTarget.new('wren', 'w1', 'fig'),
          Dude::Helpers::Target::MoveTarget.new('heron', 'h1', 'plum')
        ]
      end

      before do
        mock(Dude::Dom::Jobs::Sort).new('fig') { sorter }
        mock(Dude::Dom::Jobs::Sort).new('plum') { sorter }
        mock(sorter).call.twice
        mock(terminal).puts('sorted: fig').ordered
        mock(terminal).puts('sorted: plum').ordered
      end

      it('sorts each dom') { run }
    end

    context 'when a dude has no dom' do
      let(:dudes) do
        [
          Dude::Helpers::Target::MoveTarget.new('wren', 'w1', nil),
          Dude::Helpers::Target::MoveTarget.new('dew', 'd1', 'fig')
        ]
      end

      before do
        mock(Dude::Dom::Jobs::Sort).new('fig') { sorter }
        mock(sorter).call
        mock(terminal).puts('sorted: fig')
      end

      it('sorts the other dom') { run }
    end

    context 'when the set is empty' do
      let(:dudes) { [] }

      before { dont_allow(Dude::Dom::Jobs::Sort).new }

      it('sorts nothing') { run }
    end
  end
end
