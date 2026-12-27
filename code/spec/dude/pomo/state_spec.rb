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

  context 'with no POMO_STATUS_FILE' do
    before { ENV.delete('POMO_STATUS_FILE') }

    it 'defaults to /tmp/pomo.status and /tmp/pomo.lock' do
      expect([sut.status_path, sut.lock_path])
        .to eq(%w[/tmp/pomo.status /tmp/pomo.lock])
    end
  end

  describe '#read' do
    it 'is nil with no status file' do
      expect(sut.read).to be_nil
    end

    context 'with a transitioning status' do
      before { File.write(status, "transitioning|1700000000|2\n") }

      it 'is nil' do
        expect(sut.read).to be_nil
      end
    end

    context 'with a work status of round 3' do
      before { File.write(status, "work|1700000000|3\n") }

      it 'reads the label, the end time and the round' do
        expect(sut.read).to eq(['work', 1_700_000_000, 3])
      end
    end

    context 'with a break status with no round' do
      before { File.write(status, 'break|1700000300') }

      it 'takes the round as 1' do
        expect(sut.read).to eq(['break', 1_700_000_300, 1])
      end
    end
  end

  describe '#write' do
    context 'with a work phase of round 2' do
      before { sut.write('work', 1_700_000_000, 2) }

      it 'writes one line of label, end time and round' do
        expect(File.read(status)).to eq("work|1700000000|2\n")
      end
    end

    context 'with a long break of round 4' do
      before { sut.write('long break', 1_700_000_900, 4) }

      it 'reads back what it wrote' do
        expect(sut.read).to eq(['long break', 1_700_000_900, 4])
      end
    end
  end

  describe 'lock' do
    it 'has no pid with no lock file' do
      expect(sut.locked_pid).to be_nil
    end

    context 'with pid 4242 locked' do
      before { sut.lock(4242) }

      it 'reads back the pid it wrote' do
        expect(sut.locked_pid).to eq(4242)
      end

      it 'writes the lock beside the status file' do
        expect(File.read(lock)).to eq("4242\n")
      end
    end
  end

  describe '#clear' do
    context 'with a status and a lock' do
      before do
        sut.write('work', 1_700_000_000, 1)
        sut.lock(4242)
        sut.clear
      end

      it 'takes the status and the lock away' do
        expect([File.exist?(status), File.exist?(lock)]).to eq([false, false])
      end
    end

    context 'with no file' do
      it 'does nothing' do
        expect { sut.clear }.not_to raise_error
      end
    end
  end
end
