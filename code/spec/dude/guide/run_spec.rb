require 'rbconfig'
require 'timeout'
require 'dude/guide/run'
require_relative '../../helpers/gone'
require_relative '../../helpers/bound'

RSpec.describe Dude::Guide::Run do
  include_context 'made-up home'
  include Gone
  include Bound

  around do |example|
    ENV['CLAUDE_CODE_SESSION_ID'] = 'outside'
    example.run
  ensure
    ENV.delete('CLAUDE_CODE_SESSION_ID')
  end

  let(:script) do
    <<~'RUBY'
      puts "session=#{ENV.key?('CLAUDE_CODE_SESSION_ID')}"
    RUBY
  end

  let(:kill_script) do
    ['sh', '-c', 'trap "" HUP; sleep 60 & echo $$ $!; wait']
  end

  let(:background) { ['sh', '-c', 'trap "" HUP; sleep 60 & echo $!'] }
  let(:up) { ['sh', '-c', 'trap "" HUP; echo up; sleep 60'] }
  let(:forks) { ['sh', '-c', 'sleep 60 & echo $!; sleep 60'] }

  def read_until(run, pattern)
    out = +''
    within(5) { out << (run.read || break) until out.match?(pattern) }
    out
  end

  it 'does not give the child the claude session id' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    out = +''
    within(5) { loop { out << (run.read || break) } }
    within(5) { run.code }
    expect(out).to include 'session=false'
  ensure
    end_run(run)
  end

  it 'gives the child DUDE_GUIDE' do
    script = 'puts "guide=#{ENV.fetch("DUDE_GUIDE", "none")}"'
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    out = read_until(run, /guide=\S+\r?\n/)
    within(5) { run.code }

    expect(out).to include 'guide=1'
  ensure
    end_run(run)
  end

  it 'gives the end code of the child' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', 'exit 3'])
    run = described_class.new(['x'], [24, 80])
    within(5) { loop { run.read || break } }
    expect(within(5) { run.code }).to eq 3
  ensure
    end_run(run)
  end

  it 'sends no signal to a command that ended, and keeps its grandchild' do
    stub_const('Dude::Guide::Run::DUDE', background)
    run = described_class.new(['x'], [24, 80])
    child = nil
    begin
      out = read_until(run, /(\d+)\r?\n/)
      child = out[/(\d+)\r?\n/, 1].to_i
      expect(gone?(run.instance_variable_get(:@pid))).to be true
      allow(Process).to receive(:kill).and_call_original
      group = -run.instance_variable_get(:@pid)
      expect(Process).not_to receive(:kill).with(anything, group)
      within(5) { run.stop }
      expect { Process.kill(0, child) }.not_to raise_error
    ensure
      end_run(run)
      Process.kill('KILL', child) if child && !zombie_or_gone?(child)
    end
  end

  it 'kills the child and its grandchild on stop' do
    stub_const('Dude::Guide::Run::DUDE', kill_script)
    run = described_class.new(['x'], [24, 80])
    child = grandchild = nil
    begin
      out = read_until(run, /(\d+) (\d+)\r?\n/)
      child, grandchild = out.match(/(\d+) (\d+)\r?\n/).captures.map(&:to_i)
      within(5) { run.stop }
      expect([gone?(child), gone?(grandchild)]).to eq [true, true]
    ensure
      end_run(run)
      if grandchild && !zombie_or_gone?(grandchild)
        Process.kill('KILL', grandchild)
      end
    end
  end

  it 'ends the whole group when stop comes before the group is up' do
    stub_const('Dude::Guide::Run::DUDE', forks)
    run = described_class.new(['x'], [24, 80])
    pid = run.instance_variable_get(:@pid)
    within(5) { sleep 0.01 until Process.getpgid(pid) == pid }
    background = read_until(run, /(\d+)\r?\n/)[/(\d+)\r?\n/, 1].to_i
    within(5) { run.stop }
    expect([gone?(pid), gone?(background)]).to eq [true, true]
  ensure
    end_run(run)
    if background && !zombie_or_gone?(background)
      Process.kill('KILL', background)
    end
  end

  it 'gives 137 to a code call that waits while stop ends the child' do
    stub_const('Dude::Guide::Run::DUDE', ['sh', '-c', 'trap "" HUP; sleep 60'])
    run = described_class.new(['x'], [24, 80])
    waiting = Thread.new { run.code }
    sleep 0.1
    within(5) { run.stop }
    expect(within(5) { waiting.value }).to eq 137
  ensure
    end_run(run)
  end

  it 'gives 137 and comes back when a KILL does not land' do
    stub_const('Dude::Guide::Run::DUDE', ['sh', '-c', 'trap "" HUP; sleep 60'])
    run = described_class.new(['x'], [24, 80])
    pid = run.instance_variable_get(:@pid)
    allow(run).to receive(:signal).and_call_original
    allow(run).to receive(:signal).with('KILL')
    waiting = Thread.new { run.code }
    sleep 0.1
    within(10) { run.stop }
    expect(within(5) { waiting.value }).to eq 137
  ensure
    Process.kill('KILL', -pid) if pid && !zombie_or_gone?(pid)
  end

  it 'signals the group one time when two stops come at once' do
    stub_const('Dude::Guide::Run::DUDE', up)
    run = described_class.new(['x'], [24, 80])
    pid = run.instance_variable_get(:@pid)
    read_until(run, /up\r?\n/)
    allow(Process).to receive(:kill).and_call_original
    first = Thread.new { run.stop }
    sleep 0.1
    second = Thread.new { run.stop }
    sleep 0.1
    expect { Process.kill(0, pid) }.not_to raise_error
    within(10) { [first, second].each(&:join) }
    expect(Process).to have_received(:kill).with('HUP', anything).once
  ensure
    end_run(run)
    Process.kill('KILL', -pid) if pid && !zombie_or_gone?(pid)
  end

  it 'ends the wait by the clock when each step is slow' do
    stub_const('Dude::Guide::Run::DUDE', up)
    run = described_class.new(['x'], [24, 80])
    pid = run.instance_variable_get(:@pid)
    read_until(run, /up\r?\n/)
    allow(Process).to receive(:waitpid2).and_wrap_original do |original, *args|
      sleep 0.2
      original.call(*args)
    end
    within(5) { run.stop }
    expect(gone?(pid)).to be true
  ensure
    end_run(run)
    Process.kill('KILL', -pid) if pid && !zombie_or_gone?(pid)
  end

  it 'returns at once when stop comes again after a KILL that did not land' do
    stub_const('Dude::Guide::Run::DUDE', up)
    run = described_class.new(['x'], [24, 80])
    pid = run.instance_variable_get(:@pid)
    read_until(run, /up\r?\n/)
    allow(run).to receive(:signal).and_call_original
    allow(run).to receive(:signal).with('KILL')
    within(10) { run.stop }
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    within(5) { run.stop }
    expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).to be < 1
  ensure
    Process.kill('KILL', -pid) if pid && !zombie_or_gone?(pid)
  end

  it 'returns the code when a background child keeps the output open' do
    stub_const('Dude::Guide::Run::DUDE', background)
    run = described_class.new(['x'], [24, 80])
    child = nil
    begin
      out = read_until(run, /(\d+)\r?\n/)
      child = out[/(\d+)\r?\n/, 1].to_i
      expect(within(5) { run.code }).to eq 0
      within(5) { run.stop }
      expect { Process.kill(0, child) }.not_to raise_error
    ensure
      end_run(run)
      Process.kill('KILL', child) if child
    end
  end

  it 'gives the code of a child that writes more than the pty holds' do
    script = 'puts "x" * 100_000; exit 3'
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    expect(within(5) { run.code }).to eq 3
  ensure
    end_run(run)
  end

  it 'gives the code of a child that writes after a pause' do
    script = 'sleep 2.5; puts "x" * 100_000; exit 3'
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    expect(within(10) { run.code }).to eq 3
  ensure
    end_run(run)
  end

  it 'gives nil to a read that stop comes into' do
    stub_const('Dude::Guide::Run::DUDE', ['sh', '-c', 'sleep 60'])
    run = described_class.new(['x'], [24, 80])
    reading = Thread.new { run.read }
    sleep 0.1
    within(5) { run.stop }
    expect(within(5) { reading.value }).to be_nil
  ensure
    end_run(run)
  end

  it 'gives a typed ;x to the child as one argument, no shell' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', 'p ARGV'])
    run = described_class.new(['global', ';x'], [24, 80])
    out = read_until(run, /\]\r?\n/)
    within(5) { run.code }
    expect(out).to include '["global", ";x"]'
  ensure
    end_run(run)
  end

  it 'stop comes back while a child writes and nobody reads' do
    script = 'loop { puts "x" * 1000 }'
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    sleep 0.5
    within(5) { run.stop }
  ensure
    end_run(run)
  end
end
