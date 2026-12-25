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
    Process.kill('TERM', pid)
  rescue Errno::ESRCH
    nil
  end

  def stand_in_pid
    File.write(File.join(@dir, 'timer.sh'), "sleep 600\n")
    pid = Process.spawn(
      'sh', File.join(@dir, 'timer.sh'), out: File::NULL, err: File::NULL
    )
    Process.detach(pid)
    pid
  end

  it 'starts a work phase and says so' do
    expect { sut.on }.to output("pomo started: 25 min (work)\n").to_stdout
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
    dead = Process.spawn('true')
    Process.wait(dead)
    File.write(lock, "#{dead}\n")
    expect { sut.on }.to output("pomo started: 25 min (work)\n").to_stdout
  end

  it 'starts when the lock holds a live pid of another program' do
    other = Process.spawn('sleep', '600')
    Process.detach(other)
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
    let(:timer) { described_class.new(clock: -> { 1000 }, sleeper: sleeper) }

    it 'sleeps each phase of one full cycle in order' do
      timer.chain(Dude::Pomo::Phase.first)
      expect(slept).to eq([1500, 300, 1500, 300, 1500, 300, 1500, 900, 1500])
    end

    it 'leaves the status at the last phase it started' do
      timer.chain(Dude::Pomo::Phase.first)
      expect(state.read).to eq(['work', 2500, 1])
    end
  end
end
