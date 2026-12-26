require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/park'
require 'fileutils'

describe Dude::Dudes::Sleep::Park do
  include RR::DSL

  let(:sut) { described_class.new('robin', session, parked, seat) }
  let(:parked) { Dude::Dudes::Sleep::Parked.new(path) }
  let(:seat) { Dude::Dudes::Sleep::Seat.new(silos) }
  let(:silos) { '/fixture/silos.json' }
  let(:path) { '/fixture/.claude/dude/off.json' }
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
    {
      'ANTHROPIC_MODEL' => nil,
      'CLAUDE_CODE_SUBAGENT_MODEL' => nil
    }
  end
  let(:status) { Object.new }
  let(:out) { "done\n" }
  let(:err) { '' }
  let(:files) { {} }
  let(:calls) { [] }

  before do
    stub(File).exist?(path) { files.key?(path) }
    stub(JSON).load_file(path) { JSON.parse(files.fetch(path)) }
    stub(FileUtils).mkdir_p
    stub(File).write { |file, content| files[file] = content }
    stub(File).rename { |from, to| files[to] = files.delete(from) }
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--json') do
      [JSON.generate(live), '', status]
    end
    stub(Dude::Launch::Child).capture2('claude', 'agents', '--all', '--json') do
      [JSON.generate(all), '', status]
    end
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', 'stop', job, chdir: '.'
    ) do
      calls << [:stop, files.key?(path)]
      [out, err, status]
    end
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', 'rm', job, chdir: '.'
    ) do
      calls << [:rm]
      [out, err, status]
    end
    stub(status).success? { true }
    stub(Dude::Dudes::Sleep::Scratch).new(job) { scratch }
    stub(scratch).park
    stub(Dude::Job::Find).new('sessionId', session) { finder }
    stub(finder).call { found }
    stub(Dude::Job::Find).new('resumeSessionId', session) { resume_finder }
    stub(resume_finder).call { resumed }
    stub(JSON).load_file(state_path) { state_file }
    stub(File).exist?(order_path) { orders.key?(order_path) }
    stub(File).read(order_path) { orders.fetch(order_path) }
    stub(seat).call
  end

  let(:orders) { {} }
  let(:order_path) { '/fixture/.claude/jobs/1a2b3c4d/order' }

  let(:scratch) { Object.new }
  let(:finder) { Object.new }
  let(:found) { nil }
  let(:resume_finder) { Object.new }
  let(:resumed) { nil }
  let(:state_path) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }
  let(:state_file) { { 'respawnFlags' => respawn } }
  let(:respawn) do
    [
      '--name', 'robin', '--add-dir', cwd, '--settings', '{"env":{}}',
      '--model', 'opus', '--dangerously-skip-permissions'
    ]
  end

  context 'when the job has respawn flags' do
    let(:found) { state_path }

    it 'saves the flags without the name' do
      sut.call
      expect(parked.read).to eq(
        'robin' => {
          'id' => session, 'cwd' => cwd, 'job' => job,
          'flags' => [
            '--add-dir', cwd, '--settings', '{"env":{}}',
            '--model', 'opus', '--dangerously-skip-permissions'
          ]
        }
      )
    end
  end

  context 'when the respawn flags have the name as one token' do
    let(:found) { state_path }
    let(:respawn) { ['--name=robin', '--add-dir', cwd, '--model', 'opus'] }

    it 'saves the flags without the name' do
      sut.call
      expect(parked.read.dig('robin', 'flags'))
        .to eq(['--add-dir', cwd, '--model', 'opus'])
    end
  end

  context 'when the name is a flag that only starts like it' do
    let(:found) { state_path }
    let(:respawn) { ['--names=x', '--name', 'robin', '--model', 'opus'] }

    it 'keeps the other flag and saves the flags without the name' do
      sut.call
      expect(parked.read.dig('robin', 'flags'))
        .to eq(['--names=x', '--model', 'opus'])
    end
  end

  context 'when the job is found by its resume session id' do
    let(:resumed) { state_path }

    it 'saves the flags of that job' do
      sut.call
      expect(parked.read).to eq(
        'robin' => {
          'id' => session, 'cwd' => cwd, 'job' => job,
          'flags' => [
            '--add-dir', cwd, '--settings', '{"env":{}}',
            '--model', 'opus', '--dangerously-skip-permissions'
          ]
        }
      )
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

    before { orders[order_path] = '6' }

    it 'saves them in the row, the label apart from the folder' do
      sut.call
      expect(parked.read).to eq(
        'robin' => {
          'id' => session, 'cwd' => cwd, 'job' => job, 'flags' => [],
          'color' => 'green', 'label' => '/made/label',
          'originCwd' => '/made/origin', 'order' => '6'
        }
      )
    end
  end

  context 'when the job has no state.json' do
    it 'keeps the row without flags' do
      sut.call
      expect(parked.read).to eq(
        'robin' => { 'id' => session, 'cwd' => cwd, 'job' => job }
      )
    end
  end

  context 'when the state.json has no respawnFlags' do
    let(:found) { state_path }
    let(:state_file) { {} }

    it 'keeps the row without flags' do
      sut.call
      expect(parked.read).to eq(
        'robin' => { 'id' => session, 'cwd' => cwd, 'job' => job }
      )
    end
  end

  it 'saves the row, then stops the session, then removes it' do
    sut.call
    expect(calls).to eq([[:stop, true], [:rm]])
  end

  it 'seats the dude in the roster with its session, after it removes' do
    stub(seat).call { |*args| calls << [:seat, *args] }
    sut.call
    expect(calls)
      .to eq([[:stop, true], [:rm], [:seat, 'robin', session, live.first]])
  end

  it 'keeps the row of the session in the parked file' do
    sut.call
    expect(parked.read).to eq(
      'robin' => { 'id' => session, 'cwd' => cwd, 'job' => job }
    )
  end

  it 'moves the tmp folder after it stops and before it removes' do
    stub(scratch).park { calls << [:move] }
    sut.call
    expect(calls).to eq([[:stop, true], [:move], [:rm]])
  end

  it 'raises when the move fails, and removes nothing' do
    stub(scratch).park { raise Errno::EACCES, 'off' }
    expect { sut.call }
      .to raise_error(Dude::Dudes::Claude::Failed, /Permission denied/)
    expect(calls).to eq([[:stop, true]])
  end

  it 'keeps the row when the move fails' do
    stub(scratch).park { raise Errno::EACCES, 'off' }
    expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed)
    expect(parked.read).to eq(
      'robin' => { 'id' => session, 'cwd' => cwd, 'job' => job }
    )
  end

  it 'keeps the row and the tmp folder when claude rm fails' do
    failing = Object.new
    stub(failing).success? { false }
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', 'rm', job, chdir: '.'
    ) do
      ['', 'gone', failing]
    end
    mock(scratch).park
    expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed, 'gone')
    expect(parked.read).to eq(
      'robin' => { 'id' => session, 'cwd' => cwd, 'job' => job }
    )
  end

  it 'writes no seat row when the stop fails' do
    failing = Object.new
    stub(failing).success? { false }
    stub(Dude::Launch::Child).capture3(
      unset, 'claude', 'stop', job, chdir: '.'
    ) do
      ['', 'gone', failing]
    end
    dont_allow(seat).call
    expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed, 'gone')
  end

  it 'yields before it saves and stops' do
    sut.call { calls << [:yield] }
    expect(calls.first).to eq([:yield])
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

    before do
      stub(Dude::Job::Find).new('sessionId', later) { missing }
      stub(Dude::Job::Find).new('resumeSessionId', later) { missing }
      stub(missing).call
    end

    it 'finds the job by its id, saves the new session, stops and removes it' do
      sut.call
      expect(calls).to eq([[:stop, true], [:rm]])
      expect(parked.read).to eq(
        'robin' => { 'id' => later, 'cwd' => cwd, 'job' => job }
      )
    end
  end

  context 'when the dude is busy' do
    let(:state) { 'busy' }

    it 'raises that it is busy, and neither saves nor stops nor removes' do
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Busy, 'busy')
      expect(calls).to be_empty
      expect(files).to be_empty
    end

    it 'raises before it yields' do
      expect { sut.call { calls << [:yield] } }
        .to raise_error(Dude::Dudes::Claude::Busy, 'busy')
      expect(calls).to be_empty
    end

    it 'writes no seat row' do
      dont_allow(seat).call
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Busy)
    end
  end

  context 'when the job has a sub that still runs' do
    let(:found) { state_path }
    let(:state_file) { { 'inFlight' => { 'kinds' => ['local_agent'] } } }

    it 'raises that it is busy and stops nothing' do
      expect { sut.call }
        .to raise_error(Dude::Dudes::Claude::Busy, 'busy')
      expect(calls).to be_empty
    end
  end

  context 'when the job has only other kinds in flight' do
    let(:found) { state_path }
    let(:state_file) do
      { 'inFlight' => { 'kinds' => %w[session_cron local_bash] } }
    end

    it 'stops it, then removes it' do
      expect(sut.call).to be(true)
      expect(calls).to eq([[:stop, true], [:rm]])
    end
  end

  context 'when the session is stopped' do
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'stopped')] }

    it 'saves the row and removes the job, without stopping it' do
      expect(sut.call).to be(true)
      expect(calls).to eq([[:rm]])
      expect(parked.read).to eq(
        'robin' => { 'id' => session, 'cwd' => cwd, 'job' => job }
      )
    end
  end

  context 'when the live session is done' do
    let(:state) { 'done' }

    it 'stops it, then removes it' do
      expect(sut.call).to be(true)
      expect(calls).to eq([[:stop, true], [:rm]])
    end
  end

  context 'when a dead job is done and has no pid' do
    let(:sut) do
      described_class.new('robin', session, parked, seat, dead: true)
    end
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'done')] }

    it 'removes the job without a stop call' do
      dont_allow(Dude::Launch::Child).capture3(
        unset, 'claude', 'stop', job, chdir: '.'
      )
      expect(sut.call).to be(true)
      expect(calls).to eq([[:rm]])
    end
  end

  context 'when the session is idle but not live' do
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'idle')] }

    it 'does nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect(sut.call).to be_nil
    end
  end

  context 'when the session is not live' do
    let(:live) { [] }

    it 'does nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect(sut.call).to be_nil
    end
  end

  context 'when the live row has no session id' do
    let(:job) { session[0, 8] }
    let(:live) do
      [
        {
          'name' => 'robin', 'id' => job, 'cwd' => cwd,
          'state' => 'idle', 'status' => 'idle'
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
      stub(JSON).load_file(other) { { 'respawnFlags' => [flag] } }
    end

    it 'saves no flags of another job' do
      sut.call
      expect(parked.read.dig('robin', 'flags')).to be_nil
    end
  end

  context 'when the dead session is removed for rm' do
    let(:sut) do
      described_class.new('robin', session, parked, seat, dead: true)
    end
    let(:live) { [] }
    let(:other) do
      { 'name' => 'robin', 'sessionId' => 'other', 'id' => '9z9z9z9z' }
    end
    let(:all) { [other, row.merge('state' => 'idle')] }
    let(:none) { Object.new }

    before do
      stub(Dude::Job::Find).new('sessionId', 'other') { none }
      stub(Dude::Job::Find).new('resumeSessionId', 'other') { none }
      stub(none).call
      stub(Dude::Dudes::Sleep::Scratch).new('9z9z9z9z') { none }
      stub(none).park
      [job, other['id']].each do |id|
        stub(Dude::Launch::Child).capture3(
          unset, 'claude', 'stop', id, chdir: '.'
        ) do
          calls << [:stop, id]
          [out, err, status]
        end
        stub(Dude::Launch::Child).capture3(
          unset, 'claude', 'rm', id, chdir: '.'
        ) do
          calls << [:rm, id]
          [out, err, status]
        end
      end
    end

    it 'removes the job of that session only, without a stop' do
      expect(sut.call).to be(true)
      expect(calls).to eq([[:rm, job]])
      expect(parked.read).to eq(
        'robin' => { 'id' => session, 'cwd' => cwd, 'job' => job }
      )
    end
  end

  context 'when the dead session is only for off' do
    let(:live) { [] }
    let(:all) { [row.merge('state' => 'idle')] }

    it 'does nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect(sut.call).to be_nil
    end
  end

  context 'when the live session has no job' do
    let(:live) do
      [
        {
          'name' => 'robin', 'sessionId' => session, 'cwd' => cwd, 'pid' => 4242
        }
      ]
    end

    it 'raises that it has no job and saves nothing' do
      dont_allow(Dude::Launch::Child).capture3
      expect { sut.call }.to raise_error(Dude::Dudes::Claude::Failed, 'no job')
      expect(files).to be_empty
    end

    it 'raises before it yields' do
      expect { sut.call { calls << [:yield] } }
        .to raise_error(Dude::Dudes::Claude::Failed, 'no job')
      expect(calls).to be_empty
    end
  end
end
