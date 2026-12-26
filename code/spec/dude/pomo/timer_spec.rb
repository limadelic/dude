require_relative '../../spec_helper'
require 'dude/pomo/state'
require 'dude/pomo/timer'
require 'tmpdir'

describe Dude::Pomo::Timer do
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
  let(:sut) { described_class.new(clock: -> { 1000 }) }
  let(:lock) { File.join(@dir, 'pomo.lock') }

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

  def stand_in_pid
    File.write(File.join(@dir, 'timer.sh'), "sleep 600\n")
    spawn_quiet('sh', File.join(@dir, 'timer.sh'))
  end

  it 'starts a work phase and says so' do
    expect { sut.on }.to output("pomo started: 25 min (work)\n").to_stdout
  end

  it 'starts a break phase and says so' do
    break_phase = Dude::Pomo::Phase.named('break')
    expect { sut.on(break_phase) }
      .to output("pomo started: 5 min (break)\n").to_stdout
  end

  it 'writes the status with the end of the phase' do
    expect { sut.on }.to output(/started/).to_stdout
    expect(state.read).to eq(['work', 2500, 1])
  end

  it 'ends the phase 25 minutes from the wall clock by default' do
    expect { described_class.new.on }.to output(/started/).to_stdout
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

  it 'says already running when the lock holds a live timer.sh' do
    pid = stand_in_pid
    File.write(lock, "#{pid}\n")
    expect { sut.on }.to output("pomo already running\n").to_stdout
  ensure
    stop(pid)
  end

  it 'starts no second timer when one runs' do
    expect { sut.on }.to output(/started/).to_stdout
    pid = File.read(lock).to_i
    expect { sut.on }.to output("pomo already running\n").to_stdout
    expect(File.read(lock).to_i).to eq(pid)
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
    let(:timer) { described_class.new(clock: -> { morning }, sleeper: sleeper) }

    it 'sleeps each phase of one full cycle in order' do
      timer.chain(Dude::Pomo::Phase.first)
      expect(slept).to eq([1500, 300, 1500, 300, 1500, 300, 1500, 900, 1500])
    end

    it 'leaves the status at the last phase it started' do
      timer.chain(Dude::Pomo::Phase.first)
      expect(state.read).to eq(['work', morning + 1500, 1])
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
    let(:timer) { described_class.new(clock: clock, sleeper: sleeper) }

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
  end
end
