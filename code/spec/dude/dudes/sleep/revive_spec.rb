require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/revive'

module Dude
  module Dudes
    module Sleep
      describe Revive do
        subject(:result) { sut.call }

        let(:sut) do
          described_class.new(launches, parked: parked, agents: agents)
        end
        let(:launches) { { 'robin' => job } }
        let(:job) { '1a2b3c4d' }
        let(:parked) { Object.new }
        let(:agents) { Object.new }
        let(:restore) { Object.new }
        let(:live) { [{ 'id' => job, 'pid' => 4242 }] }
        let(:idle) { [{ 'id' => job, 'state' => 'idle' }] }

        context 'when the session comes up at the third look' do
          before do
            stub(Clock).now { Time.at(0) }
            mock(agents).rows { [] }.times(2)
            mock(agents).rows { live }
            mock(Clock).pause(0.5).times(2)
            mock(Restore).new('robin', job, parked) { restore }
            mock(restore).call
          end

          it('restores the dude that came up') { expect(result).to eq({}) }
        end

        context 'when the state of the dude that came up is not there' do
          subject(:failed) do
            sut.call
            sut.failed
          end

          before do
            mock(Clock).now { Time.at(0) }
            mock(agents).rows { live }
            mock(Restore).new('robin', job, parked) { restore }
            mock(restore).call { raise Claude::Failure::Failed, no_state }
          end

          let(:no_state) { 'the session did not start' }

          it('fails the dude') { expect(failed).to eq('robin' => no_state) }

          context 'when the next run starts' do
            subject(:next_failed) do
              failed
              described_class.new({}, parked:, agents:).failed
            end

            it('starts with no failed dude') { expect(next_failed).to eq({}) }
          end
        end

        context 'when two dudes come up and only one has no state' do
          subject(:failed) do
            sut.call
            sut.failed
          end

          let(:launches) { { 'robin' => job, 'wren' => '5e6f7a8b' } }
          let(:live) do
            [
              { 'id' => job, 'pid' => 4242 },
              { 'id' => '5e6f7a8b', 'pid' => 4243 }
            ]
          end
          let(:wren) { Object.new }

          before do
            mock(Clock).now { Time.at(0) }
            mock(agents).rows { live }
            mock(Restore).new('robin', job, parked) { restore }
            mock(restore).call { raise Claude::Failure::Failed, no_state }
            mock(Restore).new('wren', '5e6f7a8b', parked) { wren }
            mock(wren).call
          end

          let(:no_state) { 'the session did not start' }
          let(:expected) { { 'robin' => no_state } }

          it('fails only the one with no state') do
            expect(failed).to eq(expected)
          end
        end

        context 'when no session comes up in 60 s' do
          let(:states) { { 'robin' => 'idle' } }

          before do
            mock(Clock).now { Time.at(0) }
            mock(Clock).now { Time.at(59.5) }
            mock(Clock).now { Time.at(60) }
            mock(agents).rows { [{ 'id' => job }] }.times(2)
            stub(agents).rows('--all') { idle }
            mock(Clock).pause(0.5)
            dont_allow(Restore).new
          end

          it('returns the state of the dude') { expect(result).to eq(states) }

          context 'when two dudes are launched' do
            let(:launches) { { 'robin' => job, 'wren' => '5e6f7a8b' } }
            let(:states) { { 'robin' => 'idle', 'wren' => 'no session' } }

            it('returns the state of each') { expect(result).to eq(states) }
          end
        end

        context 'when parked and agents are not given' do
          let(:sut) { described_class.new(launches) }

          before do
            mock(Parked).new { parked }
            mock(Claude::Agents).new { agents }
            mock(agents).rows { live }
            mock(Restore).new('robin', job, parked) { restore }
            mock(restore).call
          end

          it('reads the parked file and agents') { expect(result).to eq({}) }
        end

        context 'when nothing is launched' do
          let(:launches) { {} }

          before { dont_allow(agents).rows }

          it('looks at nothing and returns nothing') do
            expect(result).to eq({})
          end
        end
      end
    end
  end
end
