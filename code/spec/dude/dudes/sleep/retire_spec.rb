require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/retire'

module Dude
  module Dudes
    module Sleep
      describe Retire do
        let(:sut) { described_class.new('otter', 'o1') }
        let(:park) { Object.new }
        let(:roster) { Object.new }

        before do
          stub(Park).new('otter', 'o1', dead: true) { park }
          stub(Roster).new { roster }
        end

        describe '#call' do
          context 'when the park works' do
            before do
              mock(park).call.ordered
              mock(roster).remove('dudes', 'otter', 'o1').ordered
            end

            it 'parks the dude, then strikes its row' do
              sut.call
            end
          end

          context 'when the park fails' do
            before do
              stub(park).call { raise Claude::Failure::Failed, 'no room' }
              mock(roster).remove('dudes', 'otter', 'o1')
            end

            it 'strikes the row, then raises' do
              expect { sut.call }.to raise_error(Claude::Failure::Failed)
            end
          end

          context 'when the park is busy' do
            before do
              stub(park).call { raise Claude::Failure::Busy, 'busy' }
              dont_allow(roster).remove
            end

            it 'does not strike the row and raises' do
              expect { sut.call }.to raise_error(Claude::Failure::Busy)
            end
          end
        end
      end
    end
  end
end
