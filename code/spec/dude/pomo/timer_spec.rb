require_relative '../../spec_helper'
require 'dude/pomo/state'
require 'dude/pomo/timer'
require 'tmpdir'

describe Dude::Pomo::Timer do
  include RR::DSL

  around do |example|
    old = ENV.fetch('POMO_STATUS_FILE', nil)
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      ENV['POMO_STATUS_FILE'] = File.join(@dir, 'pomo.status')
      example.run
      stop_locked
    end
  ensure
    ENV['POMO_STATUS_FILE'] = old
  end

  let(:state) { Dude::Pomo::State.new }
  let(:alert) { Object.new }
  let(:rung) { [] }
  let(:sut) { described_class.new(clock: -> { 1000 }, alert: alert) }
  let(:lock) { File.join(@dir, 'pomo.lock') }

  before { stub(alert).ring { |phase| rung << phase.label } }

  def stop_locked
    pid = File.exist?(lock) ? File.read(lock).to_i : 0
    Process.kill('TERM', pid) if pid.positive?
  rescue Errno::ESRCH
    nil
  end

  def stop(pid)
    Process.kill('TERM', -pid)
  rescue Errno::ESRCH
    nil
  end

  def spawn_quiet(*cmd)
    pid = Process.spawn(*cmd, pgroup: true, out: File::NULL, err: File::NULL)
    Process.detach(pid)
    pid
  end

  it 'starts a work phase and says so' do
    expect { sut.on }.to output("pomo started: 25 min (work)\n").to_stdout
  end

  it 'says the break phase it starts' do
    stub(sut).start { nil }
    expect { sut.on(Dude::Pomo::Phase.named('break')) }
      .to output("pomo started: 5 min (break)\n").to_stdout
  end

  it 'writes the status with the end of the phase' do
    expect { sut.on }.to output(/started/).to_stdout
    expect(state.read).to eq(['work', 2500, 1])
  end

  it 'ends the phase 25 minutes from the wall clock by default' do
    expect { described_class.new(alert: alert).on }
      .to output(/started/).to_stdout
    _label, end_time, _round = state.read
    expect(end_time).to be_within(2).of(Time.now.to_i + 1500)
  ensure
    stop_locked
  end

  it 'locks the pid of the timer it started' do
    expect { sut.on }.to output(/started/).to_stdout
    expect(Process.kill(0, File.read(lock).to_i)).to eq(1)
  end

  it 'detaches the timer it starts' do
    expect(Process).to receive(:detach).and_call_original
    expect { sut.on }.to output(/started/).to_stdout
  end

  it 'starts when the lock holds a dead pid' do
    dead = Process.spawn('true', out: File::NULL, err: File::NULL)
    Process.wait(dead)
    File.write(lock, "#{dead}\n")
    expect { sut.on }.to output("pomo started: 25 min (work)\n").to_stdout
  end

  it 'starts when the lock holds a live pid of another program' do
    other = spawn_quiet('sleep', '600')
    File.write(lock, "#{other}\n")
    expect { sut.on }.to output("pomo started: 25 min (work)\n").to_stdout
  ensure
    stop(other)
  end

  describe '#chain' do
    let(:slept) { [] }
    let(:sleeper) do
      lambda do |secs|
        slept << secs
        raise StopIteration if slept.size == 9
      end
    end
    let(:morning) { Time.local(2026, 12, 25, 9).to_i }
    let(:timer) do
      described_class.new(clock: -> { morning }, sleeper: sleeper, alert: alert)
    end

    before { state.write('work', morning + 1500, 1) }

    it 'sleeps each phase of one full cycle in order' do
      timer.chain(Dude::Pomo::Phase.first)
      expect(slept).to eq([1500, 300, 1500, 300, 1500, 300, 1500, 900, 1500])
    end

    it 'leaves the status at the last phase it started' do
      timer.chain(Dude::Pomo::Phase.first)
      expect(state.read).to eq(['work', morning + 1500, 1])
    end

    it 'rings the alert at the end of each phase' do
      timer.chain(Dude::Pomo::Phase.first)
      expect(rung.first(2)).to eq(['work', 'break'])
    end

    it 'does not ring when the status is gone at the end of a phase' do
      gone = described_class.new(
        clock: -> { morning }, sleeper: ->(_secs) { state.clear }, alert: alert
      )
      gone.chain(Dude::Pomo::Phase.first)
      expect(rung).to eq([])
    end

    it 'ends the chain when the status is gone after the alert' do
      stub(alert).ring { state.clear }
      timer.chain(Dude::Pomo::Phase.first)
      expect([slept, state.read]).to eq([[1500], nil])
    end
  end

  describe 'quiet hours' do
    let(:slept) { [] }
    let(:during) { [] }
    let(:lunch_end) { Time.local(2026, 12, 25, 13).to_i }
    let(:clock) { -> { @now } }
    let(:kept) { spawn_quiet('sleep', '600') }
    after { stop(kept) }

    let(:sleeper) do
      lambda do |secs|
        slept << secs
        during << [state.read, File.exist?(lock)]
        @now += secs
        raise StopIteration if slept.size == 3
      end
    end
    let(:timer) do
      described_class.new(clock: clock, sleeper: sleeper, alert: alert)
    end

    before { state.write('work', 0, 1) }

    def start_at(hour, min)
      @now = Time.local(2026, 12, 25, hour, min).to_i
    end

    it 'pauses from 12:10 to 13:00 and then runs the break' do
      start_at(11, 45)
      timer.chain(Dude::Pomo::Phase.first)
      expect(slept).to eq([1500, 3000, 300])
    end

    it 'shows paused until 13:00 with the lock kept' do
      start_at(11, 45)
      state.lock(kept)
      timer.chain(Dude::Pomo::Phase.first)
      expect(during[1]).to eq([['paused', lunch_end, 1], true])
    end

    it 'clears the status and the lock at 16:30 and ends the chain' do
      start_at(16, 5)
      state.write('work', 0, 4)
      state.lock(kept)
      timer.chain(Dude::Pomo::Phase.first)
      expect([slept, File.exist?(state.status_path), File.exist?(lock)])
        .to eq(
          [[1500], false, false]
        )
    end

    it 'still rings the last phase at 16:20 and then ends' do
      start_at(16, 5)
      timer.chain(Dude::Pomo::Phase.first)
      expect([rung, slept, state.read]).to eq([['work'], [1500], nil])
    end
  end
end
