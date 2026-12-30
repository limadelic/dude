require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/retire'

module Dude
  module Dudes
    module Sleep
      describe Retire do
        let(:sut) { described_class.new('otter', 'o1') }
        let(:park) { Object.new }
        let(:bin) { Object.new }
        Bin = Moves::Trash::Bin

        before do
          stub(Park).new('otter', 'o1', dead: true) { park }
        end

        describe '#call' do
          context 'when the park works' do
            before do
              mock(park).call.ordered
              stub(Bin).new('otter', 'o1') { bin }
              mock(bin).call.ordered
            end

            it('parks, then trashes the dude') { sut.call }
          end

          context 'when the park fails' do
            before do
              stub(park).call { raise Claude::Failure::Failed, 'no room' }
              stub(Bin).new('otter', 'o1') { bin }
              mock(bin).call
            end

            it('trashes the dude, then raises') do
              expect { sut.call }.to raise_error(Claude::Failure::Failed)
            end
          end

          context 'when the park is busy' do
            before do
              stub(park).call { raise Claude::Failure::Busy, 'busy' }
              dont_allow(Bin).new
            end

            it('keeps the dude and raises') do
              expect { sut.call }.to raise_error(Claude::Failure::Busy)
            end
          end
        end
      end
    end
  end
end
