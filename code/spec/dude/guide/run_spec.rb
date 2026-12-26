require 'rbconfig'
require 'timeout'
require 'dude/guide/run'
require_relative '../../helpers/gone'

RSpec.describe Dude::Guide::Run do
  include_context 'made-up home'
  include Gone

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

  def read_until(run, pattern)
    out = +''
    Timeout.timeout(5) { out << (run.read || break) until out.match?(pattern) }
    out
  end

  it 'does not give the child the claude session id' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    out = +''
    Timeout.timeout(5) { loop { out << (run.read || break) } }
    run.code
    expect(out).to include 'session=false'
  end

  it 'gives the child DUDE_GUIDE' do
    script = 'puts "guide=#{ENV.fetch("DUDE_GUIDE", "none")}"'
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    out = read_until(run, /guide=\S+\r?\n/)
    run.code

    expect(out).to include 'guide=1'
  end

  it 'gives the end code of the child' do
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', 'exit 3'])
    run = described_class.new(['x'], [24, 80])
    Timeout.timeout(5) { loop { run.read || break } }
    expect(run.code).to eq 3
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
      run.stop
      expect { Process.kill(0, child) }.not_to raise_error
    ensure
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
      run.stop
      expect([gone?(child), gone?(grandchild)]).to eq [true, true]
    ensure
      run.stop
      if grandchild && !zombie_or_gone?(grandchild)
        Process.kill('KILL', grandchild)
      end
    end
  end

  it 'ends the whole group when stop comes before the group is up' do
    stub_const('Dude::Guide::Run::DUDE', ['sh', '-c', 'sleep 60 & sleep 60'])
    run = described_class.new(['x'], [24, 80])
    pid = run.instance_variable_get(:@pid)
    Timeout.timeout(5) { sleep 0.01 until Process.getpgid(pid) == pid }
    run.stop
    expect(gone?(pid)).to be true
  end

  it 'gives 137 to a code call that waits while stop ends the child' do
    stub_const('Dude::Guide::Run::DUDE', ['sh', '-c', 'trap "" HUP; sleep 60'])
    run = described_class.new(['x'], [24, 80])
    waiting = Thread.new { run.code }
    sleep 0.1
    run.stop
    expect(waiting.value).to eq 137
  end

  it 'signals the group one time when two stops come at once' do
    stub_const('Dude::Guide::Run::DUDE', ['sleep', '60'])
    run = described_class.new(['x'], [24, 80])
    allow(Process).to receive(:kill).and_call_original
    2.times.map { Thread.new { run.stop } }.each(&:join)
    expect(Process).to have_received(:kill).with('HUP', anything).once
  end

  it 'returns the code when a background child keeps the output open' do
    stub_const('Dude::Guide::Run::DUDE', background)
    run = described_class.new(['x'], [24, 80])
    child = nil
    begin
      out = read_until(run, /(\d+)\r?\n/)
      child = out[/(\d+)\r?\n/, 1].to_i
      expect(run.code).to eq 0
      run.stop
      expect { Process.kill(0, child) }.not_to raise_error
    ensure
      Process.kill('KILL', child) if child
    end
  end

  it 'gives the code of a child that writes more than the pty holds' do
    script = 'puts "x" * 100_000; exit 3'
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    Timeout.timeout(5) { expect(run.code).to eq 3 }
  end

  it 'gives the code of a child that writes after a pause' do
    script = 'sleep 2.5; puts "x" * 100_000; exit 3'
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    Timeout.timeout(10) { expect(run.code).to eq 3 }
  ensure
    run&.stop
  end

  it 'gives nil to a read that stop comes into' do
    stub_const('Dude::Guide::Run::DUDE', ['sh', '-c', 'sleep 60'])
    run = described_class.new(['x'], [24, 80])
    reading = Thread.new { run.read }
    sleep 0.1
    run.stop
    expect(reading.value).to be_nil
  end

  it 'stop comes back while a child writes and nobody reads' do
    script = 'loop { puts "x" * 1000 }'
    stub_const('Dude::Guide::Run::DUDE', [RbConfig.ruby, '-e', script])
    run = described_class.new(['x'], [24, 80])
    sleep 0.5
    Timeout.timeout(5) { run.stop }
  end
end
