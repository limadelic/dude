require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/park'

describe Dude::Dudes::Sleep::Park do
  include RR::DSL

  let(:sut) { described_class.new('robin', session, parked, seat, dead: dead) }
  let(:dead) { false }
  let(:result) { sut.call }
  let(:error) do
    sut.call { calls << [:yield] }
    nil
  rescue StandardError => e
    e
  end
  let(:parked) { Object.new }
  let(:seat) { Object.new }
  let(:failed) { Dude::Dudes::Claude::Failed }
  let(:busy) { Dude::Dudes::Claude::Busy }
  let(:session) { '1f23195b-1111-4222-8333-444455556666' }
  let(:job) { '1a2b3c4d' }
  let(:cwd) { '/fixture/dom/robin' }
  let(:state) { 'idle' }
  let(:live) do
    [
      {
        'name' => 'robin', 'sessionId' => session, 'id' => job,
        'cwd' => cwd, 'state' => state, 'status' => state, 'pid' => 4242
      }
    ]
  end
  let(:row) do
    { 'name' => 'robin', 'sessionId' => session, 'id' => job, 'cwd' => cwd }
  end
  let(:all) { live }
  let(:unset) do
    { 'ANTHROPIC_MODEL' => nil, 'CLAUDE_CODE_SUBAGENT_MODEL' => nil }
  end
  let(:status) { Object.new }
  let(:failing) { Object.new }
  let(:out) { "done\n" }
  let(:err) { '' }
  let(:stop_result) { [out, err, status] }
  let(:rm_result) { [out, err, status] }
  let(:moved) { calls << [:move] }
  let(:calls) { [] }
  let(:orders) { {} }
  let(:order_path) { '/fixture/.claude/jobs/1a2b3c4d/order' }
  let(:scratch) { Object.new }
  let(:finder) { Object.new }
  let(:found) { nil }
  let(:resumer) { Object.new }
  let(:resumed) { nil }
  let(:state_path) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }
  let(:state_file) { { 'respawnFlags' => respawn } }
  let(:flags) do
    [
      '--add-dir', cwd, '--settings', '{"env":{}}',
      '--model', 'opus', '--dangerously-skip-permissions'
    ]
  end
  let(:respawn) { ['--name', 'robin', *flags] }
  let(:saved) { [:save, 'robin', session, cwd, nil, { 'job' => job }] }
  let(:seat_call) { [:seat, 'robin', session, live.first] }
  let(:parking) { [[:stop], [:move], [:rm]] }
  let(:done) { [saved, *parking, seat_call] }
  let(:stopped) { [[:yield], saved, [:stop]] }
  let(:removing) { [[:yield], saved, [:stop], [:move], [:rm]] }

  before do
    stub(File).exist?(order_path) { orders.key?(order_path) }
    stub(File).read(order_path) { orders.fetch(order_path) }
    stub(File).read(state_path, encoding: Encoding::UTF_8) do
      JSON.generate(state_file)
    end
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') do
      [JSON.generate(live), '', status]
    end
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--all', '--json') do
      [JSON.generate(all), '', status]
    end
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', 'stop', job, chdir: '.'
    ) do
      calls << [:stop]
      stop_result
    end
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', 'rm', job, chdir: '.'
    ) do
      calls << [:rm]
      rm_result
    end
    stub(status).success? { true }
    stub(Dude::Dudes::Sleep::Scratch).new(job) { scratch }
    stub(scratch).park { moved }
    stub(Dude::Job::Find).new('sessionId', session) { finder }
    stub(finder).call { found }
    stub(Dude::Job::Find).new('resumeSessionId', session) { resumer }
    stub(resumer).call { resumed }
    stub(parked).save { |*args| calls << [:save, *args] }
    stub(seat).call { |*args| calls << [:seat, *args] }
  end

  context 'when the job has respawn flags' do
    let(:found) { state_path }
    let(:saved) { [:save, 'robin', session, cwd, flags, { 'job' => job }] }

    before { result }

    it('saves the flags without the name') { expect(calls.first).to eq(saved) }
  end

  context 'when the respawn flags have the name as one token' do
    let(:found) { state_path }
    let(:respawn) { ['--name=robin', '--add-dir', cwd, '--model', 'opus'] }
    let(:saved) do
      [
        :save, 'robin', session, cwd, ['--add-dir', cwd, '--model', 'opus'],
        { 'job' => job }
      ]
    end

    before { result }

    it('saves the flags without the name') { expect(calls.first).to eq(saved) }
  end

  context 'when the name is a flag that only starts like it' do
    let(:found) { state_path }
    let(:respawn) { ['--names=x', '--name', 'robin', '--model', 'opus'] }
    let(:saved) do
      [
        :save, 'robin', session, cwd, ['--names=x', '--model', 'opus'],
        { 'job' => job }
      ]
    end

    before { result }

    it('keeps the other flag') { expect(calls.first).to eq(saved) }
  end

  context 'when the respawn flags have no name' do
    let(:found) { state_path }
    let(:respawn) { ['--model', 'opus'] }
    let(:saved) do
      [
        :save, 'robin', session, cwd, ['--model', 'opus'],
        { 'job' => job }
      ]
    end

    before { result }

    it('keeps the flags') { expect(calls.first).to eq(saved) }
  end

  context 'when the job is found by its resume session id' do
    let(:resumed) { state_path }
    let(:saved) { [:save, 'robin', session, cwd, flags, { 'job' => job }] }

    before { result }

    it('saves the flags of that job') { expect(calls.first).to eq(saved) }
  end

  context 'when the job has a color, a label, an origin and an order' do
    let(:found) { state_path }
    let(:state_file) do
      {
        'color' => 'green', 'cwd' => '/made/label',
        'originCwd' => '/made/origin', 'respawnFlags' => []
      }
    end
    let(:saved) do
      [
        :save, 'robin', session, cwd, [],
        {
          'color' => 'green', 'label' => '/made/label',
          'originCwd' => '/made/origin', 'order' => '6', 'job' => job
        }
      ]
    end

    before { orders[order_path] = '6' }
    before { result }

    it('keeps the label apart') { expect(calls.first).to eq(saved) }
  end

  context 'when the job has no state.json' do
    before { result }

    it('keeps the row without flags') { expect(calls.first).to eq(saved) }
  end

  context 'when the state.json has no respawnFlags' do
    let(:found) { state_path }
    let(:state_file) { {} }

    before { result }

    it('keeps the row without flags') { expect(calls.first).to eq(saved) }
  end

  context 'when the live session is idle' do
    before { result }

    it('saves, stops, then removes it') { expect(calls).to eq(done) }

    it('seats the dude in the roster') { expect(calls.last).to eq(seat_call) }

    it('moves the tmp folder') { expect(calls.slice(1, 3)).to eq(parking) }
  end

  context 'when a block is given' do
    let(:result) { sut.call { calls << [:yield] } }

    before { result }

    it('yields before it saves') { expect(calls.first).to eq([:yield]) }
  end

  context 'when the move fails' do
    let(:moved) { raise Errno::EACCES, 'off' }

    before { error }

    it('raises a failure') { expect(error).to be_a(failed) }

    it('says the move failed') { expect(error.message).to match(/denied/) }

    it('removes nothing') { expect(calls).to eq(stopped) }
  end

  context 'when claude rm fails' do
    let(:rm_result) { ['', 'gone', failing] }

    before do
      stub(failing).success? { false }
      error
    end

    it('raises with the message of rm') { expect(error.message).to eq('gone') }

    it('moves the tmp folder once') { expect(calls).to eq(removing) }
  end

  context 'when the stop fails' do
    let(:stop_result) { ['', 'gone', failing] }

    before do
      stub(failing).success? { false }
      error
    end

    it('raises the message of stop') { expect(error.message).to eq('gone') }

    it('writes no seat row') { expect(calls).to eq(stopped) }
  end

  context 'when the session changed and the job id is the same' do
    let(:session) { '1a2b3c4d-1111-4222-8333-444455556666' }
    let(:later) { '9e8d7c6b-2222-4333-8444-555566667777' }
    let(:missing) { Object.new }
    let(:live) do
      [
        {
          'name' => 'robin', 'sessionId' => later, 'id' => job,
          'cwd' => cwd, 'state' => 'idle', 'status' => 'idle', 'pid' => 4242
        }
      ]
    end
    let(:saved) { [:save, 'robin', later, cwd, nil, { 'job' => job }] }

    before do
      stub(Dude::Job::Find).new('sessionId', later) { missing }
      stub(Dude::Job::Find).new('resumeSessionId', later) { missing }
      stub(missing).call
    end
    before { result }

    it('saves the new session first') { expect(calls).to eq(done) }
  end

  context 'when the dude is busy' do
    let(:state) { 'busy' }

    before { error }

    it('raises that it is busy') { expect(error).to be_a(busy) }

    it('says it is busy') { expect(error.message).to eq('busy') }

    it('does nothing else') { expect(calls).to be_empty }
  end

  context 'when the job has a sub that still runs' do
    let(:found) { state_path }
    let(:state_file) { { 'inFlight' => { 'kinds' => ['local_agent'] } } }

    before { error }

    it('raises that it is busy') { expect(error.message).to eq('busy') }

    it('stops nothing') { expect(calls).to be_empty }
  end

  context 'when the job has only other kinds in flight' do
    let(:found) { state_path }
    let(:state_file) do
      { 'inFlight' => { 'kinds' => %w[session_cron local_bash] } }
    end

    before { result }

    it('returns true') { expect(result).to be(true) }

    it('stops it, then removes it') { expect(calls).to eq(done) }
  end

  context 'when the session is stopped' do
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'stopped')] }
    let(:seat_call) { [:seat, 'robin', session, all.first] }
    let(:removed) { [saved, [:move], [:rm], seat_call] }

    before { result }

    it('returns true') { expect(result).to be(true) }

    it('removes the job without a stop') { expect(calls).to eq(removed) }
  end

  context 'when the live session is done' do
    let(:state) { 'done' }

    before { result }

    it('returns true') { expect(result).to be(true) }

    it('stops it, then removes it') { expect(calls).to eq(done) }
  end

  context 'when a dead job is done and has no pid' do
    let(:dead) { true }
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'done')] }
    let(:seat_call) { [:seat, 'robin', session, all.first] }
    let(:removed) { [saved, [:move], [:rm], seat_call] }

    before { result }

    it('returns true') { expect(result).to be(true) }

    it('removes the job without a stop call') { expect(calls).to eq(removed) }
  end

  context 'when the session is idle but not live' do
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'idle')] }

    it('does nothing') { expect([result, calls]).to eq([nil, []]) }
  end

  context 'when the session is not live' do
    let(:live) { [] }

    it('does nothing') { expect([result, calls]).to eq([nil, []]) }
  end

  context 'when a dead session still has a pid' do
    let(:dead) { true }
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'idle', 'pid' => 4242)] }

    it('does nothing') { expect([result, calls]).to eq([nil, []]) }
  end

  context 'when there is no session id' do
    let(:session) { nil }
    let(:dead) { true }
    let(:live) { [] }
    let(:all) do
      [{ 'name' => 'robin', 'id' => job, 'cwd' => cwd, 'state' => 'idle' }]
    end

    it('does nothing') { expect([result, calls]).to eq([nil, []]) }
  end

  context 'when the live row has no session id' do
    let(:job) { session[0, 8] }
    let(:live) do
      [
        {
          'name' => 'robin', 'id' => job, 'cwd' => cwd,
          'state' => 'idle', 'status' => 'idle', 'pid' => 4242
        }
      ]
    end
    let(:other) { '/fixture/.claude/jobs/other/state.json' }
    let(:flag) { '--dangerously-skip-permissions' }

    before do
      stub.proxy(Dude::Job::Find).new('sessionId', nil)
      stub.proxy(Dude::Job::Find).new('resumeSessionId', nil)
      stub(Dir).home { '/fixture' }
      stub(Dir).glob('/fixture/.claude/jobs/*/state.json') { [other] }
      stub(File).read(other) { JSON.generate('respawnFlags' => [flag]) }
    end
    before { result }

    it('saves no flags of another job') { expect(calls.first[4]).to be_nil }
  end

  context 'when the dead session is removed for rm' do
    let(:dead) { true }
    let(:live) { [] }
    let(:other) do
      { 'name' => 'robin', 'sessionId' => 'other', 'id' => '9z9z9z9z' }
    end
    let(:all) { [other, row.merge('state' => 'idle')] }
    let(:seat_call) { [:seat, 'robin', session, all.last] }
    let(:removed) { [saved, [:move], [:rm], seat_call] }

    before { result }

    it('returns true') { expect(result).to be(true) }

    it('removes the job of that session only') { expect(calls).to eq(removed) }
  end

  context 'when the live session has no job' do
    let(:live) do
      [
        {
          'name' => 'robin', 'sessionId' => session, 'cwd' => cwd, 'pid' => 4242
        }
      ]
    end

    before { error }

    it('raises that it has no job') { expect(error.message).to eq('no job') }

    it('does nothing else') { expect(calls).to be_empty }
  end

  context 'when the parked file and the seat are the defaults' do
    let(:sut) { described_class.new('robin', session) }

    before do
      mock(Dude::Dudes::Sleep::Parked).new { parked }
      mock(Dude::Dudes::Sleep::Seat).new { seat }
      result
    end

    it('saves to the default parked file') { expect(calls.first).to eq(saved) }

    it('seats through the default seat') { expect(calls.last).to eq(seat_call) }
  end

  context 'when dead is not passed and the row has no pid' do
    let(:sut) { described_class.new('robin', session) }
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'idle')] }

    it('does nothing') { expect([result, calls]).to eq([nil, []]) }
  end
end
