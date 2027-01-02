require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/park'

module Dude
  module Dudes
    module Sleep
      describe Park do
        let(:failed) { Claude::Failure::Failed }
        let(:busy) { Claude::Failure::Busy }
        let(:named) { Claude::Failure::Named }
        let(:sut) do
          described_class.new('robin', session, parked, seat, dead: dead)
        end
        let(:result) { sut.call }
        let(:error) do
          result
          nil
        rescue StandardError => e
          e
        end
        let(:dead) { false }
        let(:session) { '1f23195b-1111-4222-8333-444455556666' }
        let(:later) { '9e8d7c6b-2222-4333-8444-555566667777' }
        let(:job) { '1a2b3c4d' }
        let(:cwd) { '/fixture/dom/robin' }
        let(:state_path) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }
        let(:flags) do
          [
            '--add-dir', cwd, '--settings', '{"env":{}}',
            '--model', 'opus', '--dangerously-skip-permissions'
          ]
        end
        let(:state_file) { { 'respawnFlags' => ['--name', 'robin', *flags] } }
        let(:row) do
          {
            'name' => 'robin', 'sessionId' => session, 'id' => job,
            'cwd' => cwd, 'state' => 'idle', 'status' => 'idle', 'pid' => 4242
          }
        end
        let(:live) { [row] }
        let(:all) { live }
        let(:found) { nil }
        let(:resumed) { nil }
        let(:snapshot) { {} }
        let(:parked) { Object.new }
        let(:seat) { Object.new }
        let(:agents) { Object.new }
        let(:scratch_job) { Object.new }
        let(:keeper) { Object.new }
        let(:yielded) { Object.new }
        let(:cli) { Claude::Cli }

        before do
          stub(Claude::Agents).new.with_no_args { agents }
          stub(agents).rows.with_no_args { live }
          stub(agents).rows('--all') { all }
          stub(Claude::Job::State).read(state_path) { state_file }
          stub(Claude::Job::Find).session(session) { found || resumed }
          stub(Scratch).new(job) { scratch_job }
          stub(Run::Keep).new(state_path) { keeper }
          stub(keeper).snapshot(state_file) { snapshot }
          stub(parked).read { {} }
        end

        def park_all(id: session, flags: nil, kept: {}, seated: live.first)
          saved(id, flags, kept)
          mock(Claude::Cli).run('stop', job).ordered
          removed(seated)
        end

        def remove_only(seated)
          saved(session, nil, {})
          removed(seated)
        end

        def saved(id, flags, kept)
          mock(parked).save(
            'robin', id, cwd, flags, kept.merge('job' => job)
          ).ordered
        end

        def removed(seated)
          mock(scratch_job).park.ordered
          mock(Claude::Cli).run('rm', job).ordered
          mock(seat).call('robin', session, seated).ordered
        end

        context 'when the job has respawn flags' do
          let(:found) { state_path }

          before { park_all(flags: flags) }

          it('saves the flags without the name') { expect(result).to be(true) }
        end

        context 'when the respawn flags have the name as one token' do
          let(:found) { state_path }
          let(:state_file) do
            {
              'respawnFlags' => [
                '--name=robin', '--add-dir', cwd, '--model', 'opus'
              ]
            }
          end

          before { park_all(flags: ['--add-dir', cwd, '--model', 'opus']) }

          it('saves the flags without the name') { expect(result).to be(true) }
        end

        context 'when the name is a flag that only starts like it' do
          let(:found) { state_path }
          let(:state_file) do
            {
              'respawnFlags' => [
                '--names=x', '--name', 'robin', '--model', 'opus'
              ]
            }
          end

          before { park_all(flags: ['--names=x', '--model', 'opus']) }

          it('keeps the other flag') { expect(result).to be(true) }
        end

        context 'when the job is found by its resume session id' do
          let(:resumed) { state_path }

          before { park_all(flags: flags) }

          it('saves the flags of that job') { expect(result).to be(true) }
        end

        context 'when the respawn flags have no name' do
          let(:found) { state_path }
          let(:state_file) { { 'respawnFlags' => ['--model', 'opus'] } }

          before { park_all(flags: ['--model', 'opus']) }

          it('saves the flags as they are') { expect(result).to be(true) }
        end

        context 'when the job is found by both session ids' do
          let(:found) { state_path }
          let(:resumed) { '/fixture/.claude/jobs/9e8d7c6b/state.json' }

          before { park_all(flags: flags) }

          it('takes the job found by its session id') do
            expect(result).to be(true)
          end
        end

        context 'when the job has a color, a label, an origin and an order' do
          let(:found) { state_path }
          let(:state_file) do
            {
              'color' => 'green', 'cwd' => '/made/label',
              'originCwd' => '/made/origin', 'respawnFlags' => []
            }
          end
          let(:snapshot) do
            {
              'color' => 'green', 'label' => '/made/label',
              'originCwd' => '/made/origin', 'order' => '6'
            }
          end

          before { park_all(flags: [], kept: snapshot) }

          it('keeps the label apart') { expect(result).to be(true) }
        end

        context 'when the job has no color and the parked row has blue' do
          let(:found) { state_path }
          let(:state_file) { { 'respawnFlags' => [] } }

          before do
            stub(parked).read { { 'robin' => { 'color' => 'blue' } } }
            park_all(flags: [], kept: { 'color' => 'blue' })
          end

          it('keeps the color blue') { expect(result).to be(true) }
        end

        context 'when the job has a color and the parked row has blue' do
          let(:found) { state_path }
          let(:state_file) { { 'color' => 'red', 'respawnFlags' => [] } }
          let(:snapshot) { { 'color' => 'red' } }

          before do
            stub(parked).read { { 'robin' => { 'color' => 'blue' } } }
            park_all(flags: [], kept: { 'color' => 'red' })
          end

          it('keeps the color red') { expect(result).to be(true) }
        end

        context 'when the job has no state.json' do
          before { park_all }

          it('keeps the row without flags') { expect(result).to be(true) }
        end

        context 'when the state.json has no respawnFlags' do
          let(:found) { state_path }
          let(:state_file) { {} }

          before { park_all }

          it('keeps the row without flags') { expect(result).to be(true) }
        end

        context 'when the live session is idle' do
          before { park_all }

          it('saves, stops, moves and removes it') do
            expect(result).to be(true)
          end
        end

        context 'when a block is given' do
          let(:result) { sut.call { yielded.call } }

          before do
            mock(yielded).call.ordered
            park_all
          end

          it('yields before it saves and stops') { expect(result).to be(true) }
        end

        context 'when the move fails' do
          let(:denied) { 'Permission denied - off' }

          before do
            mock(parked).save(
              'robin', session, cwd, nil, { 'job' => job }
            ).ordered
            mock(Claude::Cli).run('stop', job).ordered
            mock(scratch_job).park.ordered { raise Files::Refused, 'off' }
            dont_allow(Claude::Cli).run('rm', job)
          end

          it('raises a failure') { expect(error).to be_a(failed) }

          it('says the move failed') { expect(error.message).to eq(denied) }
        end

        context 'when claude rm fails' do
          before do
            mock(parked).save(
              'robin', session, cwd, nil, { 'job' => job }
            ).ordered
            mock(cli).run('stop', job).ordered
            mock(scratch_job).park.ordered
            mock(cli).run('rm', job).ordered { raise failed, 'gone' }
            dont_allow(seat).call
          end

          it('raises with the message of rm') do
            expect(error.message).to eq('gone')
          end

          it('raises a failure') { expect(error).to be_a(failed) }
        end

        context 'when the stop fails' do
          before do
            mock(parked).save(
              'robin', session, cwd, nil, { 'job' => job }
            ).ordered
            mock(Claude::Cli).run('stop', job).ordered do
              raise Claude::Failure::Failed, 'gone'
            end
            dont_allow(scratch_job).park
            dont_allow(seat).call
          end

          it('raises the message of stop') do
            expect(error.message).to eq('gone')
          end

          it('writes no seat row') { expect(error).to be_a(failed) }
        end

        context 'when the session changed and the job id is the same' do
          let(:session) { '1a2b3c4d-1111-4222-8333-444455556666' }
          let(:live) { [row.merge('sessionId' => later)] }

          before do
            stub(Claude::Job::Find).session(later) { found || resumed }
            park_all(id: later)
          end

          it('saves the new session first') { expect(result).to be(true) }
        end

        context 'when the dude is busy' do
          let(:live) { [row.merge('state' => 'busy', 'status' => 'busy')] }

          before do
            dont_allow(parked).save
            dont_allow(Claude::Cli).run
          end

          it('raises that it is busy') { expect(error).to be_a(busy) }

          let(:words) { 'robin is busy, try again when the work is done' }

          it('says it is busy') { expect(error.message).to eq(words) }
        end

        context 'when the dude is busy and has a block' do
          let(:live) { [row.merge('state' => 'busy', 'status' => 'busy')] }
          let(:result) { sut.call { yielded.call } }

          before do
            dont_allow(yielded).call
            dont_allow(parked).save
          end

          it('raises before it yields') { expect(error).to be_a(busy) }
        end

        context 'when the dude is busy and has no seat row' do
          let(:live) { [row.merge('state' => 'busy', 'status' => 'busy')] }

          before { dont_allow(seat).call }

          it('writes no seat row') { expect(error).to be_a(busy) }
        end

        context 'when the job has a sub that still runs' do
          let(:found) { state_path }
          let(:state_file) { { 'inFlight' => { 'kinds' => ['local_agent'] } } }

          before do
            dont_allow(parked).save
            dont_allow(Claude::Cli).run
          end

          let(:words) { 'robin is busy, try again when the work is done' }

          it('says busy for a live sub') { expect(error.message).to eq(words) }
        end

        context 'when the dude waits on a prompt of its sub' do
          let(:found) { state_path }
          let(:state_file) { { 'inFlight' => { 'kinds' => ['local_agent'] } } }
          let(:live) { [row.merge('status' => 'waiting')] }

          before { park_all }

          it('parks a waiting dude') { expect(result).to be(true) }
        end

        context 'when the job has only other kinds in flight' do
          let(:found) { state_path }
          let(:state_file) do
            { 'inFlight' => { 'kinds' => %w[session_cron local_bash] } }
          end

          before { park_all }

          it('parks a job with other kinds in flight') do
            expect(result).to be(true)
          end
        end

        context 'when another stopped session is listed first' do
          let(:live) { [] }
          let(:other) do
            {
              'name' => 'robin', 'sessionId' => later, 'id' => '9e8d7c6b',
              'cwd' => cwd, 'state' => 'stopped'
            }
          end
          let(:all) { [other, row.merge('state' => 'stopped')] }

          before { remove_only(all.last) }

          it('parks the stopped session of this dude') do
            expect(result).to be(true)
          end
        end

        context 'when a dead session is also listed as stopped' do
          let(:dead) { true }
          let(:live) { [] }
          let(:stopped_row) do
            {
              'name' => 'robin', 'sessionId' => later, 'id' => session[0, 8],
              'cwd' => cwd, 'state' => 'stopped'
            }
          end
          let(:all) { [row.except('pid'), stopped_row] }

          before do
            stub(Claude::Job::Find).session(later) { found || resumed }
            stub(Scratch).new(session[0, 8]) { scratch_job }
            mock(parked).save(
              'robin', later, cwd, nil, { 'job' => session[0, 8] }
            ).ordered
            mock(scratch_job).park.ordered
            mock(Claude::Cli).run('rm', session[0, 8]).ordered
            mock(seat).call('robin', session, stopped_row).ordered
          end

          it('parks the stopped row first') { expect(result).to be(true) }
        end

        context 'when the session is stopped' do
          let(:live) { [] }
          let(:all) { [row.merge('state' => 'stopped')] }

          before do
            dont_allow(Claude::Cli).run('stop', job)
            remove_only(all.first)
          end

          it('parks a stopped session without a stop') do
            expect(result).to be(true)
          end
        end

        context 'when the live session is done' do
          let(:live) { [row.merge('state' => 'done', 'status' => 'done')] }

          before { park_all }

          it('parks a live session that is done') { expect(result).to be(true) }
        end

        context 'when the session is done and has no pid' do
          let(:live) { [] }
          let(:all) { [row.except('pid').merge('state' => 'done')] }

          before do
            dont_allow(Claude::Cli).run('stop', job)
            remove_only(all.first)
          end

          it('parks a done session without a stop') do
            expect(result).to be(true)
          end
        end

        context 'when two done sessions with no pid share the name' do
          let(:live) { [] }
          let(:other) do
            row.except('pid').merge(
              'sessionId' => later, 'id' => '9e8d7c6b', 'state' => 'done'
            )
          end
          let(:all) { [other, row.except('pid').merge('state' => 'done')] }

          before do
            dont_allow(Claude::Cli).run('stop', job)
            remove_only(all.last)
          end

          it('parks the done session of this id') { expect(result).to be(true) }
        end

        context 'when asked if a done session with no pid is live' do
          let(:live) { [] }
          let(:all) { [row.except('pid').merge('state' => 'done')] }

          it('is live') { expect(sut.live?).to be(true) }
        end

        context 'when asked if the session is live' do
          let(:live) { [row] }

          it('is live') { expect(sut.live?).to be(true) }
        end

        context 'when a dead job is done and has no pid' do
          let(:dead) { true }
          let(:live) { [] }
          let(:all) { [row.except('pid').merge('state' => 'done')] }

          before { remove_only(all.first) }

          it('parks a dead done job without pid') { expect(result).to be(true) }
        end

        context 'when the live row is also listed as stopped' do
          let(:found) { state_path }
          let(:all) { [row.merge('state' => 'stopped')] }

          before { park_all(flags: flags) }

          it('parks the live row and stops it') { expect(result).to be(true) }
        end

        context 'when the session is idle but not live' do
          let(:live) { [] }
          let(:all) { [row.merge('state' => 'idle')] }

          before { dont_allow(parked).save }

          it('does nothing') { expect(result).to be_nil }
        end

        context 'when the session is not live' do
          let(:live) { [] }

          before { dont_allow(parked).save }

          it('does nothing') { expect(result).to be_nil }

          it('is not live') { expect(sut.live?).to be(false) }
        end

        context 'when there is no row to park' do
          let(:live) { [] }

          before { dont_allow(Scratch).new }

          it('moves no job') { expect(result).to be_nil }
        end

        context 'when there is no row to stop or remove' do
          let(:live) { [] }

          before { dont_allow(Claude::Cli).run }

          it('runs no claude') { expect(result).to be_nil }
        end

        context 'when dead and the dude was reserved with no session' do
          let(:session) { nil }
          let(:dead) { true }
          let(:live) { [] }
          let(:all) { [] }

          before { dont_allow(parked).save }

          it('does nothing') { expect(result).to be_nil }
        end

        context 'when a dead session still has a pid' do
          let(:dead) { true }
          let(:live) { [] }
          let(:all) { [row.merge('state' => 'idle')] }

          before { dont_allow(parked).save }

          it('does nothing') { expect(result).to be_nil }
        end

        context 'when the dead session is removed for rm' do
          let(:dead) { true }
          let(:live) { [] }
          let(:other) do
            { 'name' => 'robin', 'sessionId' => 'other', 'id' => '9z9z9z9z' }
          end
          let(:all) { [other, row.except('pid').merge('state' => 'idle')] }

          before { remove_only(all.last) }

          it('removes a dead session for rm') { expect(result).to be(true) }
        end

        context 'when the live session has no job' do
          let(:live) do
            [{ 'name' => 'robin', 'sessionId' => session, 'cwd' => cwd }]
          end
          let(:caught) { [error.class, error.message] }

          before do
            dont_allow(parked).save
            dont_allow(Claude::Cli).run
          end

          it('raises that it has no session') do
            expect(caught).to eq([named, 'robin has no session'])
          end

          context 'with a block' do
            let(:result) { sut.call { yielded.call } }
            let(:text) { 'robin has no session' }

            before { dont_allow(yielded).call }

            it('raises before yield') { expect(error.message).to eq(text) }
          end
        end

        context 'when the collaborators are the defaults' do
          let(:found) { state_path }
          let(:sut) { described_class.new('robin', session) }

          before do
            mock(Parked).new.with_no_args { parked }
            mock(Seat).new.with_no_args { seat }
            park_all(flags: flags)
          end

          it('parks through the default collaborators') do
            expect(result).to be(true)
          end
        end

        describe '#shelve' do
          let(:job_path) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }
          let(:job_dir) { '/fixture/.claude/jobs/1a2b3c4d' }
          let(:job_state) do
            { 'sessionId' => session, 'cwd' => cwd, 'state' => 'done' }
          end
          let(:scratch) { Object.new }
          let(:keeper) { Object.new }

          before do
            stub(Claude::Job::Find).session(session) { job_path }
            stub(Claude::Job::State).read(job_path) { job_state }
            stub(parked).read { {} }
            stub(Run::Keep).new(job_path) { keeper }
            stub(keeper).snapshot(job_state) { {} }
          end

          context 'when the job has no open work' do
            before do
              mock(parked).save('robin', session, cwd, nil, { 'job' => job })
              mock(Scratch).new(job) { scratch }
              mock(scratch).shelve(job_dir)
            end

            it('parks the row and moves the job folder') { sut.shelve }
          end

          context 'when a row is parked already' do
            before do
              stub(parked).read { { 'robin' => {} } }
              dont_allow(parked).save
              mock(Scratch).new(job) { scratch }
              mock(scratch).shelve(job_dir)
            end

            it('keeps the parked row and moves the job folder') { sut.shelve }
          end

          context 'when the job is working' do
            let(:job_state) do
              { 'sessionId' => session, 'cwd' => cwd, 'state' => 'working' }
            end

            before do
              dont_allow(parked).save
              dont_allow(Scratch).new
            end

            it('leaves the job folder where it is') { sut.shelve }
          end
        end

        context 'when dead is not passed and the row has no pid' do
          let(:sut) { described_class.new('robin', session, parked, seat) }
          let(:live) { [] }
          let(:all) { [row.except('pid').merge('state' => 'idle')] }

          before { dont_allow(parked).save }

          it('does nothing') { expect(result).to be_nil }
        end
      end
    end
  end
end
