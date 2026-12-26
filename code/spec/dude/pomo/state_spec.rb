require_relative '../../spec_helper'
require 'dude/pomo/state'
require 'tmpdir'

describe Dude::Pomo::State do
  around do |example|
    old = ENV.fetch('POMO_STATUS_FILE', nil)
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      ENV['POMO_STATUS_FILE'] = File.join(@dir, 'pomo.status')
      example.run
    end
  ensure
    ENV['POMO_STATUS_FILE'] = old
  end

  let(:sut) { described_class.new }
  let(:status) { File.join(@dir, 'pomo.status') }
  let(:lock) { File.join(@dir, 'pomo.lock') }

  it 'reads the status file from POMO_STATUS_FILE' do
    expect(sut.status_path).to eq(status)
  end

  it 'keeps the lock beside the status file with .lock' do
    expect(sut.lock_path).to eq(lock)
  end

  it 'defaults to /tmp/pomo.status and /tmp/pomo.lock' do
    ENV.delete('POMO_STATUS_FILE')
    expect([sut.status_path, sut.lock_path])
      .to eq(
        %w[/tmp/pomo.status /tmp/pomo.lock]
      )
  end

  describe '#read' do
    it 'is nil with no status file' do
      expect(sut.read).to be_nil
    end

    it 'is nil for a transitioning status' do
      File.write(status, "transitioning|1700000000|2\n")
      expect(sut.read).to be_nil
    end

    it 'reads the label, the end time and the round' do
      File.write(status, "work|1700000000|3\n")
      expect(sut.read).to eq(['work', 1_700_000_000, 3])
    end

    it 'takes the round as 1 when the file has none' do
      File.write(status, 'break|1700000300')
      expect(sut.read).to eq(['break', 1_700_000_300, 1])
    end
  end

  describe '#write' do
    it 'writes one line of label, end time and round' do
      sut.write('work', 1_700_000_000, 2)
      expect(File.read(status)).to eq("work|1700000000|2\n")
    end

    it 'reads back what it wrote' do
      sut.write('long break', 1_700_000_900, 4)
      expect(sut.read).to eq(['long break', 1_700_000_900, 4])
    end
  end

  describe 'lock' do
    it 'has no pid with no lock file' do
      expect(sut.locked_pid).to be_nil
    end

    it 'reads back the pid it wrote' do
      sut.lock(4242)
      expect(sut.locked_pid).to eq(4242)
    end

    it 'writes the lock beside the status file' do
      sut.lock(4242)
      expect(File.read(lock)).to eq("4242\n")
    end
  end

  describe '#clear' do
    it 'takes the status and the lock away' do
      sut.write('work', 1_700_000_000, 1)
      sut.lock(4242)
      sut.clear
      expect([File.exist?(status), File.exist?(lock)]).to eq([false, false])
    end

    it 'does nothing when there is no file' do
      expect { sut.clear }.not_to raise_error
    end
  end
end
