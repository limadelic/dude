require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/power/relaunch'

module Dude
  module Helpers
    module Power
      describe Relaunch do
        let(:sut) { described_class.new(targets) }
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:folder) { '/fixture/dom/fig' }
        let(:job) { '1a2b3c4d' }
        let(:parked) { Object.new }
        let(:status) { Object.new }
        let(:live) { [] }

        before do
          stub(Dudes::Sleep::Parked).new { parked }
          stub(Env).home { '/fixture' }
          stub(status).success? { true }
          stub(Shell).capture2('claude', 'agents', '--json') do
            [JSON.generate(live.map { |row| row.merge('pid' => 4242) }), status]
          end
        end

        context 'when the second on finds a live session with no state' do
          let(:targets) { [['robin', session, folder]] }
          let(:live) { [{ 'name' => 'robin', 'id' => job }] }
          let(:expected) { [['robin', :failed, 'the session did not start']] }

          before do
            stub(parked).read do
              { 'robin' => { 'id' => '5e6f7a8b', 'color' => 'green' } }
            end
            dont_allow(parked).forget
          end

          it('fails with the no state line') { expect(sut.call).to eq expected }
          it('keeps the parked row') { sut.call }
        end

        context 'when Revive fails one dude and brings up the other' do
          let(:targets) do
            [['robin', session, folder], ['wren', '9c8d7e6f-x', folder]]
          end
          let(:robin_wake) { Object.new }
          let(:wren_wake) { Object.new }
          let(:revive) { Object.new }
          let(:settled) do
            [
              ['robin', :failed, 'the session did not start'],
              ['wren', :launched, 'job2']
            ]
          end

          before do
            stub(robin_wake).call { 'job1' }
            stub(wren_wake).call { 'job2' }
            stub(Dudes::Sleep::Wake).new('robin', session, folder) do
              robin_wake
            end
            stub(Dudes::Sleep::Wake).new('wren', '9c8d7e6f-x', folder) do
              wren_wake
            end
            stub(Dudes::Sleep::Arrive).new('wren', 'job2') do
              Object.new.tap { |seat| stub(seat).call }
            end
            stub(Dudes::Sleep::Revive).new(
              {
                'robin' => 'job1',
                'wren' => 'job2'
              }
            ) do
              revive
            end
            stub(revive).call { {} }
            stub(revive).failed { { 'robin' => 'the session did not start' } }
          end

          it('settles both dudes') { expect(sut.call).to eq settled }
        end

        context 'when the seat of one dude fails and the other is seated' do
          let(:targets) do
            [['robin', session, folder], ['wren', '9c8d7e6f-x', folder]]
          end
          let(:robin_wake) { Object.new }
          let(:wren_wake) { Object.new }
          let(:revive) { Object.new }
          let(:robin_seat) { Object.new }
          let(:wren_seat) { Object.new }
          let(:settled) do
            [
              ['robin', :failed, 'robin: no transcript for job1'],
              ['wren', :launched, 'job2']
            ]
          end

          before do
            stub(robin_wake).call { 'job1' }
            stub(wren_wake).call { 'job2' }
            stub(Dudes::Sleep::Wake).new('robin', session, folder) do
              robin_wake
            end
            stub(Dudes::Sleep::Wake).new('wren', '9c8d7e6f-x', folder) do
              wren_wake
            end
            stub(Dudes::Sleep::Arrive).new('robin', 'job1') { robin_seat }
            stub(Dudes::Sleep::Arrive).new('wren', 'job2') { wren_seat }
            stub(robin_seat).call do
              raise Claude::Failure::Failed, 'no transcript for job1'
            end
            mock(wren_seat).call
            stub(Dudes::Sleep::Revive).new(
              { 'robin' => 'job1', 'wren' => 'job2' }
            ) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
          end

          it('fails the seat that failed') { expect(sut.call).to eq settled }
        end

        context 'when the dude has no session id' do
          let(:targets) { [['otter', nil, folder]] }
          let(:revive) { Object.new }
          let(:expected) { [['otter', :failed, 'otter has no session']] }

          before do
            stub(Dudes::Sleep::Revive).new({}) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
            dont_allow(Dudes::Sleep::Wake).new
          end

          it('fails the dude with no session') do
            expect(sut.call).to eq expected
          end
          it('wakes no claude for it') { sut.call }
        end

        context 'when the launch does not come up in time' do
          let(:targets) { [['otter', session, folder]] }
          let(:wake) { Object.new }
          let(:revive) { Object.new }
          let(:limit) { 60 }
          let(:message) { "otter: not live after #{limit} s, state no session" }
          let(:expected) { [['otter', :failed, message]] }

          before do
            stub(Dudes::Sleep::Wake).new('otter', session, folder) { wake }
            stub(wake).call { job }
            stub(Dudes::Sleep::Revive).new({ 'otter' => job }) { revive }
            stub(revive).call { { 'otter' => 'no session' } }
            stub(revive).failed { {} }
            dont_allow(Dudes::Sleep::Arrive).new
          end

          it('fails the dude with the time limit and its state') do
            expect(sut.call).to eq expected
          end
        end

        context 'when the launch comes up live' do
          let(:targets) { [['otter', session, folder]] }
          let(:wake) { Object.new }
          let(:revive) { Object.new }
          let(:seat) { Object.new }

          before do
            stub(Dudes::Sleep::Wake).new('otter', session, folder) { wake }
            stub(wake).call { job }
            stub(Dudes::Sleep::Revive).new({ 'otter' => job }) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
            mock(Dudes::Sleep::Arrive).new('otter', job) { seat }
            mock(seat).call
          end

          it('seats the launched dude in its dom folder') { sut.call }
        end

        context 'when the wake of the dude fails' do
          let(:targets) { [['otter', session, folder]] }
          let(:wake) { Object.new }
          let(:revive) { Object.new }
          let(:expected) { [['otter', :failed, 'otter: no room']] }

          before do
            stub(Dudes::Sleep::Wake).new('otter', session, folder) { wake }
            stub(wake).call { raise Claude::Failure::Failed, 'no room' }
            stub(Dudes::Sleep::Revive).new({}) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
          end

          it('fails the dude with its error') do
            expect(sut.call).to eq expected
          end
        end

        context 'when Wake brings up no job, the dude is reported as on' do
          let(:targets) { [['otter', session, folder]] }
          let(:wake) { Object.new }
          let(:revive) { Object.new }
          let(:expected) { [['otter', :on, false]] }

          before do
            stub(Dudes::Sleep::Wake).new('otter', session, folder) { wake }
            mock(wake).call { false }
            stub(Dudes::Sleep::Revive).new({}) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
            dont_allow(Claude::Cli).run
          end

          it('reports the dude as on') { expect(sut.call).to eq expected }
        end
      end
    end
  end
end
