require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/power/off_command'
require_relative '../../../examples/usage_examples'

module Dude
  module Helpers
    module Power
      describe OffCommand do
        let(:sut) { described_class.new(words, registry) }
        let(:words) { %w[dom fig off] }
        let(:registry) { Object.new }
        let(:lists) { Object.new }
        let(:switch) { Object.new }

        before do
          stub(Views::ListCommand).new(words, registry) { lists }
          stub(lists).listed? { false }
          stub(SwitchCommand).new(words, registry) { switch }
        end

        describe '#call' do
          context 'when a set is named' do
            before { mock(switch).off }

            it('turns the set off') { sut.call }
          end

          context 'when off is given to a minus color' do
            let(:words) { %w[dom fig -color off] }

            before { mock(switch).off }

            it('turns the set off past a minus color') { sut.call }
          end

          context 'when off is given to a color with another filter' do
            let(:words) { %w[dom fig color forks off] }

            before { mock(switch).off }

            it('turns the set off past a color filter') { sut.call }
          end

          context 'when off is given to a minus filter' do
            let(:words) { %w[dom fig -nags off] }

            before { mock(switch).off }

            it('turns the set off past a minus filter') { sut.call }
          end

          context 'when off is given a dom with a minus filter' do
            let(:words) { %w[dom fig -forks off] }

            before { mock(switch).off }

            it('turns the set off past a dom with a minus filter') { sut.call }
          end

          context 'when off has no filter' do
            let(:words) { %w[off] }

            before { stub(switch).off { raise Refusal, 'off needs a name' } }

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

            before do
              stub(lists).listed? { true }
              mock(lists).off
            end

            it('clears the rows of the list command') { sut.call }
          end
        end
      end
    end
  end
end
