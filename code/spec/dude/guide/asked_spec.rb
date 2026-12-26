require 'timeout'
require 'dude/guide/asked'

RSpec.describe Dude::Guide::Asked do
  before do
    allow_any_instance_of(described_class).to receive(:command)
      .and_return(['sh', '-c', 'kill -STOP $$; sleep 30'])
  end

  let(:run) { described_class.new(['new', 'walter'], [24, 80]) }

  after { run.stop }

  it 'sets the size of the pty for a window resize' do
    allow_any_instance_of(described_class).to receive(:command)
      .and_return(['sh', '-c', 'read x; stty size; sleep 30'])
    run.resize([30, 100])
    run.type("\n")
    text = +''
    Timeout.timeout(10) { text << run.read until text.include?('30 100') }
    expect(text).to include('30 100')
  end

  it 'waits five seconds before KILL when the child ignores HUP' do
    allow_any_instance_of(described_class).to receive(:command)
      .and_return(['sh', '-c', 'trap "" HUP; echo ready; sleep 30'])
    text = +''
    Timeout.timeout(5) { text << run.read until text.include?('ready') }
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    run.stop
    waited = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started
    expect(waited).to be > 4.5
  end

  it 'gives 503 when the child does not read and the pty is full' do
    allow_any_instance_of(described_class).to receive(:command)
      .and_return(['sh', '-c', 'stty raw -echo; echo ready; sleep 30'])
    text = +''
    Timeout.timeout(5) { text << run.read until text.include?('ready') }
    expect { Timeout.timeout(10) { run.type('x' * 1_000_000) } }
      .to raise_error(Dude::Guide::Reject) { |e| expect(e.status).to eq 503 }
  end

  it 'gives 410 when the pty fails while it waits for room' do
    allow_any_instance_of(described_class).to receive(:command)
      .and_return(['sh', '-c', 'stty raw -echo; echo ready; sleep 30'])
    allow_any_instance_of(IO).to receive(:wait_writable).and_raise(Errno::EIO)
    text = +''
    Timeout.timeout(5) { text << run.read until text.include?('ready') }
    expect { Timeout.timeout(10) { run.type('x' * 1_000_000) } }
      .to raise_error(Dude::Guide::Reject) { |e| expect(e.status).to eq 410 }
  end
end
