require_relative '../../spec_helper'
require_relative '../../../lib/dude/helpers/power/off_command'
require_relative '../../examples/usage_examples'

describe Dude::Helpers::Power::OffCommand do
  include RR::DSL

  let(:sut) { described_class.new(words, registry) }
  let(:words) { %w[dom fig off] }
  let(:registry) { Object.new }
  let(:lists) { Object.new }
  let(:switch) { Object.new }

  before do
    stub(Dude::Helpers::Views::ListCommand).new(words, registry) { lists }
    stub(lists).listed? { false }
    stub(Dude::Helpers::Power::SwitchCommand).new(words, registry) { switch }
  end

  describe '#call' do
    it 'turns the set off' do
      mock(switch).off
      sut.call
    end

    context 'when off is given to a minus color' do
      let(:words) { %w[dom fig -color off] }

      it 'turns the set off' do
        mock(switch).off
        expect { sut.call }.not_to raise_error
      end
    end

    context 'when off is given to a color with another filter' do
      let(:words) { %w[dom fig color forks off] }

      it 'turns the set off' do
        mock(switch).off
        expect { sut.call }.not_to raise_error
      end
    end

    context 'when off is given to a minus filter' do
      let(:words) { %w[dom fig -nags off] }

      it 'turns the set off' do
        mock(switch).off
        sut.call
      end
    end

    context 'when off is given a dom with a minus filter' do
      let(:words) { %w[dom fig -forks off] }

      it 'turns the set off' do
        mock(switch).off
        sut.call
      end
    end

    context 'when off has no filter' do
      let(:words) { %w[off] }

      before { stub(switch).off { raise Dude::Refusal, 'off needs a name' } }

      it_behaves_like 'the name needed', 'off'
    end

    context 'when off is given to color' do
      let(:words) { %w[color off] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to a dude in color' do
      let(:words) { %w[@ otter color off] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to a set in color' do
      let(:words) { %w[dom fig color off] }

      it_behaves_like 'the usage'
    end

    context 'when off is given to a list' do
      let(:words) { %w[nags loops off] }

      before { stub(lists).listed? { true } }

      it 'clears the rows of the list command' do
        mock(lists).off
        sut.call
      end
    end
  end
end
