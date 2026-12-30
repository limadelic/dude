require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/relaunch'

module Dude
  module Dudes
    module Sleep
      describe Relaunch do
        let(:sut) { described_class.new(targets) }
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:folder) { '/fixture/dom/fig' }
        let(:job) { '1a2b3c4d' }
        let(:parked) { Object.new }
        let(:status) { Object.new }
        let(:live) { [] }
        let(:known) { {} }
        let(:roster) do
          Object.new.tap { |doms| stub(doms).known_rows { known } }
        end

        before do
          stub(Parked).new { parked }
          stub(Run::ResumeFlags).loaded { roster }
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
            stub(Wake).new('robin', session, folder) do
              robin_wake
            end
            stub(Wake).new('wren', '9c8d7e6f-x', folder) do
              wren_wake
            end
            stub(Arrive).new('wren', 'job2') do
              Object.new.tap { |seat| stub(seat).call }
            end
            stub(Revive).new(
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
            stub(Wake).new('robin', session, folder) do
              robin_wake
            end
            stub(Wake).new('wren', '9c8d7e6f-x', folder) do
              wren_wake
            end
            stub(Arrive).new('robin', 'job1') { robin_seat }
            stub(Arrive).new('wren', 'job2') { wren_seat }
            stub(robin_seat).call do
              raise Claude::Failure::Failed, 'no transcript for job1'
            end
            mock(wren_seat).call
            stub(Revive).new(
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
            stub(Revive).new({}) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
            dont_allow(Wake).new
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
            stub(Wake).new('otter', session, folder) { wake }
            stub(wake).call { job }
            stub(Revive).new({ 'otter' => job }) { revive }
            stub(revive).call { { 'otter' => 'no session' } }
            stub(revive).failed { {} }
            dont_allow(Arrive).new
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
            stub(Wake).new('otter', session, folder) { wake }
            stub(wake).call { job }
            stub(Revive).new({ 'otter' => job }) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
            mock(Arrive).new('otter', job) { seat }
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
            stub(Wake).new('otter', session, folder) { wake }
            stub(wake).call { raise Claude::Failure::Failed, 'no room' }
            stub(Revive).new({}) { revive }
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
            stub(Wake).new('otter', session, folder) { wake }
            mock(wake).call { false }
            stub(Revive).new({}) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
            dont_allow(Claude::Cli).run
          end

          it('reports the dude as on') { expect(sut.call).to eq expected }
        end

        context 'when a launched dude is restored, seated and its dom sorted' do
          let(:targets) { [['otter', session, folder]] }
          let(:known) { { 'otter' => { 'dom' => 'fig' } } }
          let(:calls) { [] }
          let(:wake) { Object.new }
          let(:revive) { Object.new }
          let(:seat) do
            Object.new.tap { |one| stub(one).call { calls << :seat } }
          end
          let(:sorter) do
            Object.new.tap { |sort| stub(sort).call { calls << :sort } }
          end
          let(:order) { sut.call && calls }

          before do
            stub(Wake).new('otter', session, folder) { wake }
            stub(wake).call { job }
            stub(Revive).new({ 'otter' => job }) { revive }
            stub(revive).call do
              calls << :restore
              {}
            end
            stub(revive).failed { {} }
            stub(Arrive).new('otter', job) { seat }
            stub(Dom::Jobs::Sort).new('fig') { sorter }
          end

          it('sorts after the restore and the seat') do
            expect(order).to eq %i[restore seat sort]
          end
        end

        context 'when two dudes of one dom come up live' do
          let(:targets) do
            [['otter', session, folder], ['wren', '9c8d7e6f-x', folder]]
          end
          let(:known) do
            { 'otter' => { 'dom' => 'fig' }, 'wren' => { 'dom' => 'fig' } }
          end
          let(:revive) { Object.new }
          let(:seat) { Object.new.tap { |one| stub(one).call } }
          let(:sorter) { Object.new }
          let(:otter_wake) do
            Object.new.tap { |wake| stub(wake).call { 'job1' } }
          end
          let(:wren_wake) do
            Object.new.tap { |wake| stub(wake).call { 'job2' } }
          end

          before do
            stub(Wake).new('otter', session, folder) { otter_wake }
            stub(Wake).new('wren', '9c8d7e6f-x', folder) { wren_wake }
            stub(Revive).new({ 'otter' => 'job1', 'wren' => 'job2' }) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
            stub(Arrive).new(anything, anything) { seat }
            mock(Dom::Jobs::Sort).new('fig') { sorter }
            mock(sorter).call
          end

          it('sorts the dom once') { sut.call }
        end

        context 'when a dude of another dom is not launched' do
          let(:targets) do
            [['otter', session, folder], ['wren', '9c8d7e6f-x', folder]]
          end
          let(:known) do
            { 'otter' => { 'dom' => 'fig' }, 'wren' => { 'dom' => 'oak' } }
          end
          let(:revive) { Object.new }
          let(:seat) { Object.new.tap { |one| stub(one).call } }
          let(:sorter) { Object.new }
          let(:otter_wake) do
            Object.new.tap { |wake| stub(wake).call { 'job1' } }
          end
          let(:wren_wake) do
            Object.new.tap { |wake| stub(wake).call { false } }
          end

          before do
            stub(Wake).new('otter', session, folder) { otter_wake }
            stub(Wake).new('wren', '9c8d7e6f-x', folder) { wren_wake }
            stub(Revive).new({ 'otter' => 'job1' }) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
            stub(Arrive).new('otter', 'job1') { seat }
            mock(Dom::Jobs::Sort).new('fig') { sorter }
            mock(sorter).call
            dont_allow(Dom::Jobs::Sort).new('oak')
          end

          it('sorts the dom of the launched dude only') { sut.call }
        end

        context 'when the sort of the dom fails' do
          let(:targets) { [['otter', session, folder]] }
          let(:known) { { 'otter' => { 'dom' => 'fig' } } }
          let(:wake) { Object.new }
          let(:revive) { Object.new }
          let(:seat) { Object.new.tap { |one| stub(one).call } }
          let(:sorter) { Object.new }
          let(:settled) { [['otter', :launched, job]] }

          before do
            stub(Wake).new('otter', session, folder) { wake }
            stub(wake).call { job }
            stub(Revive).new({ 'otter' => job }) { revive }
            stub(revive).call { {} }
            stub(revive).failed { {} }
            stub(Arrive).new('otter', job) { seat }
            stub(Dom::Jobs::Sort).new('fig') { sorter }
            mock(sorter).call { raise Claude::Failure::Failed, 'no sort' }
          end

          it('keeps the on of the dude') { expect(sut.call).to eq settled }
        end
      end
    end
  end
end
