require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/forks/undo'

module Dude
  module Dudes
    module Birth
      module Forks
        describe Undo do
          let(:sut) { described_class.new(*items) }
          let(:items) { [Object.new, Object.new] }
          let(:error) { RuntimeError.new('boom') }
          let(:failed) { sut.call { raise error } }

          context 'when the work is done' do
            it 'returns nil' do
              expect(sut.call { 'done' }).to be_nil
            end

            context 'when nothing fails' do
              before { dont_allow(Hush).each }

              it('drops nothing') { sut.call { 'done' } }
            end
          end

          context 'when the work fails' do
            before do
              stub(Hush).quiet
              stub(Hush).each(items)
            end

            it 'returns the same error' do
              expect(failed).to be(error)
            end

            context 'when it is interrupted' do
              let(:error) { SignalException.new('TERM') }

              it 'returns the interrupt' do
                expect(failed).to be(error)
              end
            end
          end

          context 'when the items are dropped' do
            before do
              stub(Hush).each(items) { |all, &drop| all.each(&drop) }
              mock(Hush).quiet.ordered
              items.each { |item| mock(item).drop.ordered }
            end

            it('drops them in order after the signals are quiet') { failed }
          end

          context 'when the undo fails' do
            before do
              stub(Hush).quiet
              stub(Hush).each { raise 'stuck' }
            end

            it 'raises the error of the undo' do
              expect { failed }.to raise_error('stuck')
            end
          end
        end
      end
    end
  end
end
