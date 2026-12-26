require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/sleep/revive'

describe Dude::Dudes::Sleep::Revive do
  include RR::DSL

  let(:sut) do
    described_class.new(
      launches, parked: parked, agents: agents, clock: clock, sleeper: sleeper
    )
  end
  let(:launches) { { 'robin' => job } }
  let(:job) { '1a2b3c4d' }
  let(:parked) { Object.new }
  let(:agents) { Object.new }
  let(:now) { [0.0] }
  let(:clock) { -> { now.first } }
  let(:sleeper) { ->(step) { now[0] += step } }
  let(:looks) { [] }
  let(:live_look) { 3 }
  let(:live_ids) { [job] }
  let(:all_rows) { [{ 'id' => job, 'state' => 'idle' }] }
  let(:rows) { {} }

  before do
    stub(parked).forget
    stub(parked).read { rows }
    stub(agents).rows do |*flags|
      next all_rows if flags.any?

      looks << true
      next [] if looks.size < live_look

      live_ids.map { |id| { 'id' => id, 'pid' => 4242 } }
    end
  end

  context 'when the session comes up at the third look' do
    it 'forgets the parked row and returns nothing' do
      mock(parked).forget('robin')
      expect(sut.call).to eq({})
      expect(looks.size).to eq(3)
    end
  end

  context 'when the parked row has keys and the session comes up' do
    let(:rows) { { 'robin' => { 'id' => job, 'color' => 'green' } } }
    let(:keep) { Object.new }
    let(:state_path) { '/fixture/.claude/jobs/1a2b3c4d/state.json' }

    before do
      stub(Dir).home { '/fixture' }
      stub(keep).restore
    end

    it 'restores the keys into the new job, then forgets the row' do
      mock(Dude::Dudes::Sleep::Run::Keep).new(state_path) { keep }
      mock(keep).restore({ 'id' => job, 'color' => 'green' })
      mock(parked).forget('robin')
      expect(sut.call).to eq({})
    end
  end

  context 'when the parked row has a job whose scratch folder waits' do
    let(:rows) { { 'robin' => { 'id' => job, 'job' => '5e6f7a8b' } } }
    let(:keep) { Object.new }
    let(:scratch) { Object.new }

    before do
      stub(Dir).home { '/fixture' }
      stub(keep).restore
      stub(Dude::Dudes::Sleep::Run::Keep).new { keep }
    end

    it 'restores the scratch folder into the new job, then forgets the row' do
      mock(Dude::Dudes::Sleep::Scratch).new('5e6f7a8b') { scratch }
      mock(scratch).restore(job)
      mock(parked).forget('robin')
      expect(sut.call).to eq({})
    end
  end

  context 'when the parked row has a scratch folder that comes back' do
    let(:rows) { { 'robin' => { 'id' => job, 'job' => '5e6f7a8b' } } }
    let(:home) { @home }
    let(:off) { File.join(home, '.claude', 'dude', 'off', '5e6f7a8b') }
    let(:note) { File.join(home, '.claude', 'jobs', job, 'tmp', 'note') }

    around do |example|
      Dir.mktmpdir('revive') do |dir|
        @home = dir
        FileUtils.mkdir_p(off)
        File.write(File.join(off, 'note'), 'x')
        FileUtils.mkdir_p(File.join(home, '.claude', 'jobs', job))
        File.write(File.join(home, '.claude', 'jobs', job, 'state.json'), '{}')
        example.run
      end
    end

    before { stub(Dir).home { home } }

    it 'moves the scratch folder into the new job, the off folder is gone' do
      expect(sut.call).to eq({})
      expect(File.directory?(off)).to be(false)
      expect(File.read(note)).to eq('x')
    end
  end

  context 'when the job of the parked row has no state file' do
    let(:rows) { { 'robin' => { 'id' => job, 'color' => 'green' } } }

    before { stub(Dir).home { '/fixture' } }

    it 'fails with the no state line and keeps the parked row' do
      dont_allow(parked).forget
      expect(sut.call).to eq({})
      expect(sut.failed).to eq({ 'robin' => "no state for job #{job}" })
    end
  end

  context 'when two dudes are launched and only one has no state file' do
    let(:live_look) { 1 }
    let(:live_ids) { [job, '5e6f7a8b'] }
    let(:launches) { { 'robin' => job, 'wren' => '5e6f7a8b' } }
    let(:rows) { { 'robin' => { 'id' => job, 'color' => 'green' } } }

    before { stub(Dir).home { '/fixture' } }

    it 'fails the dude with no state and leaves the other one on' do
      expect(sut.call).to eq({})
      expect(sut.failed).to eq({ 'robin' => "no state for job #{job}" })
    end
  end

  context 'when the parked folder cannot be moved back' do
    let(:live_look) { 1 }
    let(:live_ids) { [job, '5e6f7a8b'] }
    let(:launches) { { 'robin' => job, 'wren' => '5e6f7a8b' } }
    let(:rows) { { 'robin' => { 'id' => job, 'job' => '5e6f7a8b' } } }
    let(:home) { @home }
    let(:off) { File.join(home, '.claude', 'dude', 'off', '5e6f7a8b') }

    around do |example|
      Dir.mktmpdir('revive') do |dir|
        @home = dir
        FileUtils.mkdir_p(off)
        FileUtils.mkdir_p(File.join(home, '.claude', 'jobs', job))
        File.write(File.join(home, '.claude', 'jobs', job, 'state.json'), '{}')
        example.run
      end
    end

    before do
      stub(Dir).home { home }
      stub(File).rename { raise Errno::EACCES }
    end

    it 'brings the dude up and forgets its parked row, the folder stays' do
      mock(parked).forget('robin')
      mock(parked).forget('wren')
      expect(sut.call).to eq({})
      expect(sut.failed).to eq({})
      expect(File.directory?(off)).to be(true)
    end
  end

  context 'when the first on failed for no state and the second on has one' do
    let(:rows) { { 'robin' => { 'id' => job, 'color' => 'green' } } }
    let(:home) { @home }

    around do |example|
      Dir.mktmpdir('revive') do |dir|
        @home = dir
        example.run
      end
    end

    it 'brings the dude up and forgets the parked row' do
      stub(Dir).home { home }
      expect(sut.call).to eq({})
      expect(sut.failed).to eq({ 'robin' => "no state for job #{job}" })

      FileUtils.mkdir_p(File.join(home, '.claude', 'jobs', job))
      File.write(File.join(home, '.claude', 'jobs', job, 'state.json'), '{}')
      second = described_class.new(
        launches, parked: parked, agents: agents, clock: clock, sleeper: sleeper
      )
      mock(parked).forget('robin')
      expect(second.call).to eq({})
      expect(second.failed).to eq({})
    end
  end

  context 'when the session never comes up' do
    let(:live_look) { Float::INFINITY }

    it 'returns its state after 60 s and keeps the parked row' do
      dont_allow(parked).forget
      expect(sut.call).to eq({ 'robin' => 'idle' })
      expect(now.first).to eq(60.0)
      expect(looks.size).to eq(121)
    end

    context 'when the job has no row' do
      let(:all_rows) { [] }

      it 'returns no job as the state' do
        expect(sut.call).to eq({ 'robin' => 'no job' })
      end
    end
  end

  context 'when two sessions are launched and neither comes up' do
    let(:live_look) { Float::INFINITY }
    let(:launches) { { 'robin' => job, 'wren' => '5e6f7a8b' } }

    it 'waits one budget of 60 s for both' do
      expect(sut.call).to eq({ 'robin' => 'idle', 'wren' => 'no job' })
      expect(looks.size).to eq(121)
    end
  end

  context 'when no clock or sleep is given' do
    let(:sut) { described_class.new(launches, parked: parked, agents: agents) }
    let(:live_look) { 1 }

    it 'uses the real clock and returns at the first live look' do
      expect(sut.call).to eq({})
      expect(looks.size).to eq(1)
    end
  end

  context 'when nothing is launched' do
    let(:launches) { {} }

    it 'looks at nothing and returns nothing' do
      dont_allow(agents).rows
      expect(sut.call).to eq({})
    end
  end
end
